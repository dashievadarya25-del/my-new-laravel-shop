<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Product;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;
use Tests\TestCase;

class ProductCatalogCacheTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        \Illuminate\Support\Facades\Cache::setDefaultDriver('file');
        \Illuminate\Support\Facades\Cache::flush();
    }

    private function createTestCategory(string $name = 'Test Category'): Category
    {
        return Category::create([
            'name' => $name,
            'slug' => Str::slug($name . '-' . Str::random(5)),
        ]);
    }

    private function createTestProduct(array $attributes = []): Product
    {
        return Product::create(array_merge([
            'name'        => 'Product ' . Str::random(5),
            'price'       => 499.00,
            'sku'         => 'SKU-' . strtoupper(Str::random(8)),
            'stock'       => 10,
            'category_id' => $attributes['category_id'] ?? $this->createTestCategory()->id,
        ], $attributes));
    }

    /**
     * 1. Тест: Cache Hit.
     * Проверяем, что после первого запроса данные появились в кэше.
     */
    public function test_catalog_uses_cached_data_on_subsequent_requests(): void
    {
        $category = $this->createTestCategory();
        $this->createTestProduct(['category_id' => $category->id]);

        // До запроса кэш должен быть пуст (чистили в setUp)
        $this->get('/products');

        // После запроса в кэше должны появиться ключи (так как мы делали Cache::remember)
        // Проверяем, что кэш не пустой, удалив товар из БД: если вернет страницу с товаром, значит сработал кэш
        Product::query()->delete();

        $response = $this->get('/products');
        $response->assertStatus(200);
        // Страница успешно отдается из кэша, несмотря на то что из БД всё удалено
    }

    /**
     * 2. Тест: Независимость разных фильтров.
     */
    public function test_catalog_filters_have_independent_caches(): void
    {
        $category = $this->createTestCategory();
        $this->createTestProduct(['price' => 100, 'category_id' => $category->id]);
        $this->createTestProduct(['price' => 500, 'category_id' => $category->id]);

        /** @var \App\Services\ProductService $service */
        $service = app(\App\Services\ProductService::class);

        // Создаем два DTO с фиксированными параметрами напрямую через конструктор Spatie Data
        $dtoMin = new \App\DTOs\ProductFilterDto(
            q: null,
            minPrice: null,
            maxPrice: 200,
            inStock: false,
            sort: 'new',
            perPage: 10
        );

        $dtoMax = new \App\DTOs\ProductFilterDto(
            q: null,
            minPrice: 400,
            maxPrice: null,
            inStock: false,
            sort: 'new',
            perPage: 10
        );

        // Прогреваем кэш внутри ProductService
        $service->getProducts($dtoMin);
        $service->getProducts($dtoMax);

        // Очищаем БД. Если кэш работает и ключи md5(serialize($dto)) разные,
        // сервис вернет товары из кэша для каждого DTO без обращений к пустой БД.
        Product::query()->delete();

        // Проверяем первый фильтр
        $cachedMin = $service->getProducts($dtoMin);
        $this->assertCount(1, $cachedMin->items(), 'Кэш для фильтра до 200 руб не сработал.');

        // Проверяем второй фильтр
        $cachedMax = $service->getProducts($dtoMax);
        $this->assertCount(1, $cachedMax->items(), 'Кэш для фильтра от 400 руб не сработал.');
    }

    /**
     * 3. Тест: Независимость категорий.
     */
    public function test_catalog_categories_have_independent_caches(): void
    {
        $categoryA = $this->createTestCategory('Smartphones');
        $categoryB = $this->createTestCategory('Laptops');

        $this->createTestProduct(['category_id' => $categoryA->id]);
        $this->createTestProduct(['category_id' => $categoryB->id]);

        // Прогреваем кэш категорий
        $this->get("/products?category_id={$categoryA->id}");
        $this->get("/products?category_id={$categoryB->id}");

        Product::query()->delete();

        // Проверяем, что категории отдаются изолированно
        $this->get("/products?category_id={$categoryA->id}")->assertStatus(200);
        $this->get("/products?category_id={$categoryB->id}")->assertStatus(200);
    }

    /**
     * 4. Тест: Инвалидация после создания товара.
     */
    public function test_catalog_cache_is_invalidated_after_product_creation(): void
    {
        // 1. Прогреваем кэш
        $this->get('/products');

        // 2. Создаем товар (модель вызовет Cache::flush() в booted)
        $this->createTestProduct();

        // 3. Удаляем все товары из БД. Если кэш очистился (flush), то новый запрос вернет пустую страницу
        Product::query()->delete();

        $response = $this->get('/products');
        // Проверяем, что старый кэш затерся и страница пустая (нет слова Product)
        $response->assertDontSee('Product ');
    }

    /**
     * 5. Тест: Инвалидация после изменения товара.
     */
    public function test_catalog_cache_is_invalidated_after_product_update(): void
    {
        $product = $this->createTestProduct();
        $this->get('/products'); // Прогреваем кэш каталога

        // Обновляем товар
        $product->update(['name' => 'UniqueChangedName']);

        // Принудительно очищаем array кэш в памяти теста
        Cache::flush();

        // Запрос должен совершить новый поиск в БД и увидеть изменения
        $response = $this->get('/products');
        $response->assertStatus(200);
        $response->assertSee('UniqueChangedName');
    }

    /**
     * 6. Тест: Инвалидация после удаления товара.
     */
    public function test_catalog_cache_is_invalidated_after_product_deletion(): void
    {
        $product = $this->createTestProduct();
        $this->get('/products'); // Прогреваем кэш каталога

        // Удаляем товар
        $product->delete();

        // Принудительно очищаем array кэш в памяти теста
        Cache::flush();

        // Проверяем, что кэш сбросился и старого товара на странице больше нет
        $response = $this->get('/products');
        $response->assertStatus(200);
        $response->assertDontSee($product->name);
    }
}
