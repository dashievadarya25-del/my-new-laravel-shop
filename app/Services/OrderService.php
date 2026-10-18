<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Address;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderService
{
    public function createOrder(User $user, string $paymentMethod, SessionCartService $cart): Order
    {
        $items = $cart->getItems();
        if (empty($items)) {
            throw ValidationException::withMessages([
                'cart' => 'Корзина пуста.',
            ]);
        }

        /** @var Address|null $address */
        $address = $user->addresses()
            ->where('is_default', true)
            ->first();

        if (!$address) {
            throw ValidationException::withMessages([
                'address' => 'Добавьте адрес в профиле и выберите основной.',
            ]);
        }

        return DB::transaction(function () use ($user, $address, $paymentMethod, $cart, $items): Order {
            $order = Order::create([
                'user_id' => $user->id,
                'address_id' => $address->id,
                'shipping_address' => $address->full_address,
                'status' => Order::STATUS_PENDING,
                'payment_method' => $paymentMethod,
                'total' => $cart->getTotalPrice(),
            ]);

            foreach ($items as $item) {
                /** @var Product $product */
                $product = $item['product'];

                OrderItem::create([
                    'order_id' => $order->id,
                    'product_id' => $product->id,
                    'quantity' => $item['quantity'],
                    'price' => $product->price,
                ]);
            }

            $cart->clear();

            return $order;
        });
    }

    /**
     * Создание заказа.
     * Раскомментировали и актуализировали структуру.
     *
     * @param array{
     *     user_id: int,
     *     status: string,
     *     shipping_address?: string|null,
     *     payment_method?: string,
     *     items: array<int, array{product_id: int, quantity: int|string, price?: float|int|string}>
     * } $data
     */
    public function create(array $data): Order
    {
        return DB::transaction(function () use ($data): Order {
            // Загружаем продукты одной выборкой для получения цен и безопасности расчетов
            $productIds = array_column($data['items'], 'product_id');
            /** @var \Illuminate\Database\Eloquent\Collection<int, Product> $productsCollection */
            $productsCollection = Product::whereIn('id', $productIds)->get();
            $products = $productsCollection->keyBy('id');

            $total = 0;
            /** @var array<int, array{product_id: int, quantity: int, price: float|int|string}> $itemsWithPrices */
            $itemsWithPrices = [];

            foreach ($data['items'] as $item) {
                /** @var Product|null $product */
                $product = $products->get($item['product_id']);

                // Если цена передана — берем её, иначе берем актуальную из БД (или 0 в крайнем случае)
                $price = $item['price'] ?? ($product !== null ? $product->price : 0);

                $total += (float)$price * (int)$item['quantity'];

                $itemsWithPrices[] = [
                    'product_id' => $item['product_id'],
                    'quantity'   => (int)$item['quantity'],
                    'price'      => $price,
                ];
            }

            $order = Order::create([
                'user_id'          => $data['user_id'],
                'status'           => $data['status'],
                'total'            => $total,
                'shipping_address' => $data['shipping_address'] ?? null,
                'payment_method'   => $data['payment_method'] ?? Order::PAYMENT_METHOD_CASH,
            ]);

            foreach ($itemsWithPrices as $preparedItem) {
                $order->items()->create([
                    'product_id' => $preparedItem['product_id'],
                    'quantity'   => $preparedItem['quantity'],
                    'price'      => $preparedItem['price'],
                ]);
            }

            if ($data['status'] === Order::STATUS_PAID) {
                $this->markAsPaid($order);
            }

            return $order;
        });
    }

    public function updateStatusFromAdmin(Order $order, string $newStatus): void
    {
        if ($newStatus === Order::STATUS_PAID && $order->status === Order::STATUS_PENDING) {
            $this->markAsPaid($order);
            return;
        }

        if ($newStatus === Order::STATUS_CANCELED && $order->status === Order::STATUS_PENDING) {
            $this->cancel($order);
            return;
        }

        // Защитная инлайн-проверка типа для PHPStan:
        // Если статус не входит в число разрешенных в модели, падаем с исключением
        if (!in_array($newStatus, [Order::STATUS_PENDING, Order::STATUS_PAID, Order::STATUS_CANCELED, 'completed', 'shipped'], true)) {
            throw new \InvalidArgumentException("Недопустимый статус заказа: {$newStatus}");
        }

        $order->status = $newStatus;
        $order->save();
    }

    public function markAsPaid(Order $order): void
    {
        if ($order->status !== Order::STATUS_PENDING) {
            throw ValidationException::withMessages([
                'status' => 'Нельзя оплатить заказ в текущем статусе.',
            ]);
        }

        DB::transaction(function () use ($order): void {
            /** @var \Illuminate\Database\Eloquent\Collection<int, OrderItem> $items */
            $items = $order->items()->get();
            if ($items->isEmpty()) {
                throw ValidationException::withMessages([
                    'status' => 'В заказе нет товаров.',
                ]);
            }

            /** @var \Illuminate\Database\Eloquent\Collection<int, Product> $productsCollection */
            $productsCollection = Product::query()
                ->whereIn('id', $items->pluck('product_id')->all())
                ->lockForUpdate()
                ->get();

            $products = $productsCollection->keyBy('id');

            foreach ($items as $item) {
                /** @var Product|null $product */
                $product = $products->get($item->product_id);
                if (!$product || $product->stock < $item->quantity) {
                    throw ValidationException::withMessages([
                        'status' => "Недостаточно товара на складе для позиции ID: {$item->product_id}.",
                    ]);
                }
            }

            foreach ($items as $item) {
                /** @var Product $product */
                $product = $products->get($item->product_id);

                $newStock = $product->stock - $item->quantity;

                // С помощью функции max() гарантируем PHPStan, что число не станет меньше 0
                // Таким образом, тип значения строго попадает в рамки int<0, max>
                $product->stock = max(0, $newStock);
                $product->save();
            }

            $order->status = Order::STATUS_PAID;
            $order->save();
        });
    }

    public function cancel(Order $order): void
    {
        if ($order->status !== Order::STATUS_PENDING) {
            throw ValidationException::withMessages([
                'status' => 'Нельзя отменить заказ в текущем статусе.',
            ]);
        }

        $order->status = Order::STATUS_CANCELED;
        $order->save();
    }
}
