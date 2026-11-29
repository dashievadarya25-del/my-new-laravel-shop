<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Models\Category;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Services\OrderService;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class OrderServiceTest extends TestCase
{
    use DatabaseTransactions;

    /**
     * Тестируем списание остатков товара на складе при оплате заказа.
     */
    public function test_product_stock_decreases_correctly_upon_order_payment(): void
    {
        $orderService = new OrderService();
        $user = User::factory()->create();
        $category = Category::firstOrCreate(
            ['slug' => 'test-stock-category'],
            ['name' => 'Тестовая категория']
        );
        $product = Product::factory()->create([
            'name'        => 'Тестовый товар для склада',
            'description' => 'Описание товара',
            'category_id' => $category->id,
            'price'       => 1000,
            'stock'       => 10,
        ]);
        $order = $orderService->create([
            'user_id' => $user->id,
            'status'  => Order::STATUS_PENDING,
            'items'   => [
                ['product_id' => $product->id, 'quantity' => 3],
            ],
        ]);

        $orderService->markAsPaid($order);

        $this->assertEquals(7, $product->fresh()->stock);
    }
}
