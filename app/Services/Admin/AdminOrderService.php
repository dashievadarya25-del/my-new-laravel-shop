<?php

declare(strict_types=1);

namespace App\Services\Admin;

use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Support\Facades\DB;

class AdminOrderService
{
    /**
     * @param array{
     *     user_id: int,
     *     status: string,
     *     total: float|int|string,
     *     payment_method: string,
     *     address_id?: int|null,
     *     shipping_address?: string|null,
     *     items: array<int, array{product_id: int, quantity: int, price: float|int|string}>
     * } $data
     */
    public function create(array $data): Order
    {
        return DB::transaction(function () use ($data) {

            $order = Order::create([
                'user_id'          => $data['user_id'],
                'status'           => $data['status'],
                'total'            => $data['total'],
                'payment_method'   => $data['payment_method'],
                'address_id'       => $data['address_id'] ?? null,
                'shipping_address' => $data['shipping_address'] ?? null,
            ]);

            foreach ($data['items'] as $item) {
                OrderItem::create([
                    'order_id'   => $order->id,
                    'product_id' => $item['product_id'],
                    'quantity'   => $item['quantity'],
                    'price'      => $item['price'],
                ]);
            }

            return $order;
        });
    }
}
