<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\DTOs\ProductFilterDto;
use App\Models\Category;
use App\Models\Product;
use App\Services\ProductService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class ProductServiceTest extends TestCase
{
    use DatabaseTransactions;

    public function test_get_products_by_category_id_returns_only_products_from_that_category(): void
    {
        $service = app(ProductService::class);

        $targetCategory = Category::create([
            'name' => 'Смартфоны',
            'slug' => 'smartphones-' . uniqid(),
        ]);

        $expectedProduct = Product::factory()->create([
            'name'        => 'Целевой смартфон',
            'description' => 'Описание',
            'category_id' => $targetCategory->id,
            'price'       => 1000,
            'stock'       => 10,
        ]);

        $otherCategory = Category::create([
            'name' => 'Ноутбуки',
            'slug' => 'laptops-' . uniqid(),
        ]);

        Product::factory()->create([
            'name'        => 'Чужой ноутбук',
            'description' => 'Описание',
            'category_id' => $otherCategory->id,
            'price'       => 2000,
            'stock'       => 5,
        ]);

        $dto = new ProductFilterDto(
            q: null,
            minPrice: null,
            maxPrice: null,
            inStock: false,
            sort: 'new',
            perPage: 10
        );



        $result = $service->getProductsByCategoryId($targetCategory->id, $dto);

        $this->assertCount(1, $result->items());

        $this->assertEquals($expectedProduct->id, $result->items()[0]->id);
        $this->assertEquals($targetCategory->id, $result->items()[0]->category_id);
    }
}
