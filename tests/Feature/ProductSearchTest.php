<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\DTOs\ProductFilterDto;
use App\Jobs\SyncProductSearchIndexJob;
use App\Models\Product;
use App\Services\ProductSearchService;
use App\Services\ProductService;
use Elastic\Elasticsearch\Client;
use Elastic\Elasticsearch\ClientBuilder;
use GuzzleHttp\Client as GuzzleClient;
use GuzzleHttp\Handler\MockHandler;
use GuzzleHttp\HandlerStack;
use GuzzleHttp\Middleware;
use GuzzleHttp\Psr7\Response;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Queue;
use Psr\Http\Message\RequestInterface;
use RuntimeException;
use Symfony\Component\HttpKernel\Exception\HttpException;
use Tests\TestCase;

class ProductSearchTest extends TestCase
{
    private MockHandler $esMockHandler;

    /**
     * @var array<int, array{request: RequestInterface, response: Response}>
     */
    private array $esHistory = [];

    protected function setUp(): void
    {
        parent::setUp();

        // Фейкаем очередь глобально, чтобы создание товаров в тестах не триггерило sync-индексацию
        Queue::fake();

        // Гарантируем in-memory SQLite без оборачивания теста в транзакцию RefreshDatabase
        config([
            'database.default' => 'sqlite',
            'database.connections.sqlite.database' => ':memory:',
            'cache.default' => 'array',
            'elasticsearch.index' => 'products_test',
            'elasticsearch.queue_connection' => 'sync',
            'elasticsearch.queue' => 'default',
        ]);
        DB::purge('pgsql');
        DB::purge('sqlite');

        Artisan::call('migrate');
        Cache::flush();

        // Подменяем HTTP-клиент внутри Elastic\Elasticsearch\Client
        $this->esHistory = [];
        $this->esMockHandler = new MockHandler();

        $handlerStack = HandlerStack::create($this->esMockHandler);
        $handlerStack->push(Middleware::history($this->esHistory));

        $guzzle = new GuzzleClient(['handler' => $handlerStack]);

        $esClient = ClientBuilder::create()
            ->setHosts(['http://localhost:9200'])
            ->setHttpClient($guzzle)
            ->build();

        $this->app->instance(Client::class, $esClient);
    }

    /**
     * @param array<string, mixed> $body
     */
    private function esJsonResponse(array $body, int $status = 200): Response
    {
        return new Response(
            $status,
            [
                'Content-Type' => 'application/json',
                'X-Elastic-Product' => 'Elasticsearch',
            ],
            json_encode($body, JSON_THROW_ON_ERROR),
        );
    }

    /**
     * @param array<string, mixed> $attributes
     */
    private function createProduct(array $attributes = []): Product
    {
        return Product::factory()->create(array_merge([
            'name' => 'Test Product',
            'price' => 1000,
            'stock' => 10,
        ], $attributes));
    }

    /**
     * 1. Порядок товаров из ES, total и пагинация
     */
    public function test_returns_products_in_elasticsearch_order_with_total_and_pagination(): void
    {
        $p1 = $this->createProduct(['id' => 10, 'name' => 'Phone A']);
        $p2 = $this->createProduct(['id' => 20, 'name' => 'Phone B']);
        $p3 = $this->createProduct(['id' => 30, 'name' => 'Phone C']);

        $this->esMockHandler->append(
            $this->esJsonResponse([
                'hits' => [
                    'total' => ['value' => 25, 'relation' => 'eq'],
                    'hits' => [
                        ['_id' => (string) $p3->id, '_score' => 9.5],
                        ['_id' => (string) $p1->id, '_score' => 7.2],
                        ['_id' => (string) $p2->id, '_score' => 5.0],
                    ],
                ],
            ]),
        );

        $this->app->instance('request', Request::create('/catalog', 'GET', ['page' => 2]));

        $dto = new ProductFilterDto(
            q: 'phone',
            minPrice: null,
            maxPrice: null,
            inStock: false,
            sort: 'relevance',
            perPage: 10,
        );

        $paginator = app(ProductService::class)->getProducts($dto);

        $this->assertSame(25, $paginator->total());
        $this->assertSame(2, $paginator->currentPage());
        $this->assertSame(10, $paginator->perPage());

        $returnedIds = collect($paginator->items())->pluck('id')->all();
        $this->assertSame([$p3->id, $p1->id, $p2->id], $returnedIds);

        $this->assertCount(1, $this->esHistory);
        $sentBody = json_decode((string) $this->esHistory[0]['request']->getBody(), true, 512, JSON_THROW_ON_ERROR);
        $this->assertSame(10, $sentBody['from']);
        $this->assertSame(10, $sentBody['size']);
    }

    /**
     * 2. Фильтры и независимость кэша для разных запросов
     */
    public function test_filters_and_cache_independence(): void
    {
        $cheap = $this->createProduct(['id' => 1, 'name' => 'Cheap Phone', 'price' => 100]);
        $expensive = $this->createProduct(['id' => 2, 'name' => 'Expensive Phone', 'price' => 5000]);

        $this->esMockHandler->append(
            $this->esJsonResponse([
                'hits' => [
                    'total' => ['value' => 1, 'relation' => 'eq'],
                    'hits' => [['_id' => (string) $cheap->id]],
                ],
            ]),
            $this->esJsonResponse([
                'hits' => [
                    'total' => ['value' => 1, 'relation' => 'eq'],
                    'hits' => [['_id' => (string) $expensive->id]],
                ],
            ]),
        );

        $service = app(ProductService::class);

        $dtoCheap = new ProductFilterDto(
            q: 'phone',
            minPrice: null,
            maxPrice: 500,
            inStock: false,
            sort: 'relevance',
            perPage: 10,
        );

        $dtoExpensive = new ProductFilterDto(
            q: 'phone',
            minPrice: 1000,
            maxPrice: null,
            inStock: false,
            sort: 'relevance',
            perPage: 10,
        );

        $res1 = $service->getProducts($dtoCheap);
        $this->assertSame([$cheap->id], collect($res1->items())->pluck('id')->all());
        $this->assertCount(1, $this->esHistory);

        $res1Cached = $service->getProducts($dtoCheap);
        $this->assertSame([$cheap->id], collect($res1Cached->items())->pluck('id')->all());
        $this->assertCount(1, $this->esHistory);

        $res2 = $service->getProducts($dtoExpensive);
        $this->assertSame([$expensive->id], collect($res2->items())->pluck('id')->all());
        $this->assertCount(2, $this->esHistory);
    }

    /**
     * 3. HTTP 503 при сбое ES без кэширования пустой или ошибочной выдачи
     */
    public function test_returns_503_on_elasticsearch_failure_and_does_not_cache_result(): void
    {
        $product = $this->createProduct(['id' => 1, 'name' => 'Laptop']);

        $this->esMockHandler->append(
            $this->esJsonResponse(['error' => 'Service Unavailable'], 503),
            $this->esJsonResponse([
                'hits' => [
                    'total' => ['value' => 1, 'relation' => 'eq'],
                    'hits' => [['_id' => (string) $product->id]],
                ],
            ], 200),
        );

        $service = app(ProductService::class);
        $dto = new ProductFilterDto(
            q: 'laptop',
            minPrice: null,
            maxPrice: null,
            inStock: false,
            sort: 'relevance',
            perPage: 10,
        );

        try {
            $service->getProducts($dto);
            $this->fail('Ожидалось исключение HttpException со статусом 503.');
        } catch (HttpException $e) {
            $this->assertSame(503, $e->getStatusCode());
        }

        $result = $service->getProducts($dto);
        $this->assertSame([$product->id], collect($result->items())->pluck('id')->all());
        $this->assertCount(2, $this->esHistory);
    }

    /**
     * 4. Постановка задачи синхронизации только после commit и отмена при rollback
     */
    public function test_dispatches_sync_job_only_after_transaction_commit_and_ignores_rollback(): void
    {
        try {
            DB::transaction(function (): void {
                $this->createProduct(['name' => 'Rolled Back Item']);
                throw new RuntimeException('Force rollback');
            });
        } catch (RuntimeException) {
            // Ожидаемый откат
        }

        Queue::assertNotPushed(SyncProductSearchIndexJob::class);
        $this->assertDatabaseCount('products', 0);

        $committedProduct = DB::transaction(function (): Product {
            $product = $this->createProduct(['name' => 'Committed Item']);
            Queue::assertNotPushed(SyncProductSearchIndexJob::class);
            return $product;
        });

        Queue::assertPushed(
            SyncProductSearchIndexJob::class,
            static fn (SyncProductSearchIndexJob $job): bool => $job->productId === $committedProduct->id,
        );
    }

    /**
     * 5. Актуальное состояние отложенной задачи (sync читает свежие данные из БД)
     */
    public function test_queued_job_indexes_fresh_model_state_from_database(): void
    {
        $product = $this->createProduct(['name' => 'Draft Name', 'price' => 100]);

        $job = new SyncProductSearchIndexJob($product->id);

        $product->updateQuietly(['name' => 'Final Actual Name', 'price' => 250]);

        $this->esMockHandler->append(
            $this->esJsonResponse(['result' => 'updated'], 200),
        );

        $job->handle(app(ProductSearchService::class));

        $this->assertCount(1, $this->esHistory);
        $request = $this->esHistory[0]['request'];
        $sentBody = json_decode((string) $request->getBody(), true, 512, JSON_THROW_ON_ERROR);
        $this->assertSame('Final Actual Name', $sentBody['name']);
        $this->assertSame('250.00', (string) $sentBody['price']);
    }
    /**
     * 6. Безопасное повторное удаление (идемпотентность при 404 not_found от ES)
     */
    public function test_safe_repeated_deletion_handles_404_gracefully(): void
    {
        $product = $this->createProduct();
        $productId = $product->id;
        $product->delete();
        $this->esMockHandler->append(
            $this->esJsonResponse(['result' => 'deleted'], 200),
            $this->esJsonResponse(['result' => 'not_found'], 404),
        );
        $searchService = app(ProductSearchService::class);
        $job = new SyncProductSearchIndexJob($productId);
        $job->handle($searchService);
        $job->handle($searchService);
        $this->assertCount(2, $this->esHistory);
        $this->assertSame('DELETE', $this->esHistory[0]['request']->getMethod());
        $this->assertSame('DELETE', $this->esHistory[1]['request']->getMethod());

    }
    /**
     * 7. Ошибка bulk-переиндексации прерывает процесс без переключения alias
     */
    public function test_bulk_reindex_error_aborts_alias_switch(): void
    {
        $this->createProduct(['name' => 'Item 1']);
        $this->createProduct(['name' => 'Item 2']);
        $this->esMockHandler->append(
            $this->esJsonResponse(['acknowledged' => true, 'shards_acknowledged' => true], 200),
            $this->esJsonResponse([
                'took' => 12,
                'errors' => true,
                'items' => [
                    ['index' => ['_id' => '1', 'status' => 201]],
                    ['index' => ['_id' => '2', 'status' => 400, 'error' => ['type' => 'mapper_parsing_exception']]],
                ],
            ], 200),
        );
        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('Elasticsearch отклонил документы. Рабочий индекс не переключён.');
        try {
            app(ProductSearchService::class)->reindex();
        } finally {
            $this->assertCount(2, $this->esHistory);
            foreach ($this->esHistory as $entry) {
                $this->assertStringNotContainsString(
                    '_aliases',
                    $entry['request']->getUri()->getPath(),
                );
            }
        }
    }
}
