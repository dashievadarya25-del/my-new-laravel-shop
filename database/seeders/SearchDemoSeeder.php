<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use Illuminate\Database\Seeder;

final class SearchDemoSeeder extends Seeder
{
    public function run(): void
    {
        $laptops = Category::query()->updateOrCreate(
            ['slug' => 'search-demo-laptops'],
            ['name' => 'Ноутбуки (Demo)']
        );

        $phones = Category::query()->updateOrCreate(
            ['slug' => 'search-demo-phones'],
            ['name' => 'Смартфоны (Demo)']
        );

        $products = [
            [
                'sku' => 'SEARCH-DEMO-ASUS',
                'name' => 'Ноутбук ASUS VivoBook 15',
                'price' => 64990.00,
                'stock' => 5,
                'category_id' => $laptops->id,
            ],
            [
                'sku' => 'SEARCH-DEMO-HONOR',
                'name' => 'Ноутбук Honor MagicBook X16',
                'price' => 72990.00,
                'stock' => 4,
                'category_id' => $laptops->id,
            ],
            [
                'sku' => 'SEARCH-DEMO-LENOVO',
                'name' => 'Ноутбук Lenovo IdeaPad Slim 5',
                'price' => 81500.00,
                'stock' => 0,
                'category_id' => $laptops->id,
            ],
            [
                'sku' => 'SEARCH-DEMO-IPHONE',
                'name' => 'Смартфон Apple iPhone 16',
                'price' => 119990.00,
                'stock' => 8,
                'category_id' => $phones->id,
            ],
            [
                'sku' => 'SEARCH-DEMO-SAMSUNG',
                'name' => 'Смартфон Samsung Galaxy S25',
                'price' => 89990.00,
                'stock' => 6,
                'category_id' => $phones->id,
            ],
        ];

        foreach ($products as $item) {
            Product::query()->updateOrCreate(
                ['sku' => $item['sku']],
                $item
            );
        }
    }
}
