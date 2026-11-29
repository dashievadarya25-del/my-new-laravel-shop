<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Product;
use Elastic\Elasticsearch\Client;
use Elastic\Elasticsearch\ClientBuilder;
use GuzzleHttp\Client as GuzzleClient;
use GuzzleHttp\Handler\MockHandler;
use GuzzleHttp\HandlerStack;
use GuzzleHttp\Psr7\Response;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

final class ProductReindexTest extends TestCase
{
    use RefreshDatabase;

    private function createTestProduct(): Product
    {
        $category = Category::create([
            'name' => 'Test Category',
            'slug' => Str::slug('test-category-' . Str::random(5)),
        ]);

        return Product::create([
            'name'        => 'Product ' . Str::random(5),
            'price'       => 499.00,
            'sku'         => 'SKU-' . strtoupper(Str::random(8)),
            'stock'       => 10,
            'category_id' => $category->id,
        ]);
    }

    public function test_bulk_error_does_not_switch_working_alias(): void
    {
        $this->createTestProduct();

        // Эмулируем ровно два ответа от Elasticsearch:
        // 1. Создание индекса -> 200 OK
        // 2. Отправка пакета bulk -> 200 OK, но с флагом "errors": true
        $mockHandler = new MockHandler([
            new Response(
                200,
                ['X-Elastic-Product' => 'Elasticsearch', 'Content-Type' => 'application/json'],
                json_encode(['acknowledged' => true], JSON_THROW_ON_ERROR)
            ),
            new Response(
                200,
                ['X-Elastic-Product' => 'Elasticsearch', 'Content-Type' => 'application/json'],
                json_encode([
                    'took' => 5,
                    'errors' => true,
                    'items' => [
                        [
                            'index' => [
                                '_id' => '1',
                                'status' => 400,
                                'error' => ['type' => 'mapper_parsing_exception'],
                            ],
                        ],
                    ],
                ], JSON_THROW_ON_ERROR)
            ),
        ]);

        $httpClient = new GuzzleClient(['handler' => HandlerStack::create($mockHandler)]);
        $esClient = ClientBuilder::create()
            ->setHosts(['http://localhost:9200'])
            ->setHttpClient($httpClient)
            ->build();

        $this->app->instance(Client::class, $esClient);

        // Запускаем Artisan-команду: она должна завершиться с кодом 1 и не дойти до updateAliases()
        $this->artisan('products:reindex', ['--batch' => 500])
            ->expectsOutputToContain('Индексация не завершена: Elasticsearch отклонил документы. Рабочий индекс не переключён.')
            ->assertExitCode(1);

        // Убеждаемся, что после bulk никаких дополнительных запросов (refresh, count, updateAliases) не отправлялось
        $this->assertSame(0, $mockHandler->count());
    }
}
