<?php

declare(strict_types=1);

namespace App\Http\Requests;

use App\Models\Product;
use Illuminate\Foundation\Http\FormRequest;

class ProductUpdateRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array{
     *     name: array<int, string>,
     *     price: array<int, string>,
     *     stock: array<int, string>,
     *     sku: array<int, string>,
     *     status: array<int, string>,
     *     image: array<int, string>,
     *     category_id: array<int, string>
     * }
     */
    public function rules(): array
    {
        $product = $this->route('product');

        $productId = ($product instanceof Product) ? $product->id : null;

        return [
            'name' => ['required', 'string'],
            'price' => ['required', 'numeric'],
            'stock' => ['required', 'integer'],
            'sku' => ['required', 'string', 'unique:products,sku,' . $productId],
            'status' => ['required', 'in:active,inactive'],
            'image' => ['nullable', 'image', 'max:2048'],
            'category_id' => ['nullable', 'exists:categories,id'],
        ];
    }
}
