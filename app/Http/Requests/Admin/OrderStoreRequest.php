<?php

declare(strict_types=1);

namespace App\Http\Requests\Admin;

use App\Models\Order;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class OrderStoreRequest extends FormRequest
{
    public function authorize(): bool
    {
        return auth()->check() && auth()->user()->hasRole('admin');
    }

    /**
     * Возвращает правила валидации с явным описанием структуры для PHPStan/Larastan.
     *
     * @return array{
     *     user_id: array<int, string>,
     *     shipping_address: array<int, string>,
     *     payment_method: array<int, string|\Illuminate\Validation\Rules\In>,
     *     status: array<int, string|\Illuminate\Validation\Rules\In>,
     *     items: array<int, string>,
     *     "items.*.product_id": array<int, string>,
     *     "items.*.quantity": array<int, string>
     * }
     */
    public function rules(): array
    {
        return [
            'user_id' => ['required', 'integer', 'exists:users,id'],

            'shipping_address' => ['required', 'string', 'max:500'],

            'payment_method' => ['required', 'string', Rule::in([Order::PAYMENT_METHOD_CASH])],
            'status' => ['required', 'string', Rule::in(array_keys(Order::STATUS_LABELS))],

            'items' => ['required', 'array', 'min:1'],

            'items.*.product_id' => ['required', 'integer', 'exists:products,id'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'user_id.required' => 'Необходимо выбрать пользователя.',
            'user_id.exists' => 'Выбранный пользователь не найден в базе данных.',
            'shipping_address.required' => 'Укажите адрес доставки.',
            'items.required' => 'Добавьте хотя бы один товар в заказ.',
            'items.*.product_id.exists' => 'Один из выбранных товаров не существует.',
            'items.*.quantity.min' => 'Количество товара не может быть меньше 1.',
        ];
    }

    /**
     * Переопределяем метод для явного приведения типов под структуру OrderService::create.
     *
     * @param null|string|array<int, string> $key
     * @param mixed $default
     * @return array{
     *     user_id: int,
     *     status: string,
     *     shipping_address: string,
     *     payment_method: string,
     *     items: array<int, array{product_id: int, quantity: int}>
     * }
     */
    public function validated($key = null, $default = null): array
    {
        /** @var array{user_id: string|int, status: string, shipping_address: string, payment_method: string, items: array<int, array{product_id: string|int, quantity: string|int}>} $validated */
        $validated = parent::validated($key, $default);

        return [
            'user_id'          => (int) $validated['user_id'],
            'status'           => $validated['status'],
            'shipping_address' => $validated['shipping_address'],
            'payment_method'   => $validated['payment_method'],
            'items'            => array_map(static function (array $item): array {
                return [
                    'product_id' => (int) $item['product_id'],
                    'quantity'   => (int) $item['quantity'],
                ];
            }, $validated['items']),
        ];
    }
}
