<?php

declare(strict_types=1);

namespace App\DTOs;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Http\UploadedFile;
use Spatie\LaravelData\Data;

class ProductDto extends Data
{
    public function __construct(
        public string $name,
        public float $price,
        public int $stock,
        public string $sku,
        public string $status,
        public ?int $category_id,
        public ?UploadedFile $image
    ) {
    }

    public static function fromRequest(FormRequest $request): self
    {
        /** @var string $name */
        $name = $request->validated('name') ?? '';

        /** @var string $sku */
        $sku = $request->validated('sku') ?? '';

        /** @var string $status */
        $status = $request->validated('status') ?? '';
        $file = $request->file('image');
        $imageInstance = ($file instanceof UploadedFile) ? $file : null;

        return new self(
            name: $name,
            price: (float) $request->validated('price'),
            stock: (int) $request->validated('stock'),
            sku: $sku,
            status: $status,
            category_id: $request->validated('category_id') ? (int) $request->validated('category_id') : null,
            image: $imageInstance,
        );
    }

    /**
     * Преобразование DTO в массив для передачи в модель/репозиторий.
     *
     * @return array{name: string, price: float, stock: int, sku: string, status: string, category_id: int|null}
     */
    public function toProductData(): array
    {
        return [
            'name' => $this->name,
            'price' => $this->price,
            'stock' => $this->stock,
            'sku' => $this->sku,
            'status' => $this->status,
            'category_id' => $this->category_id,
        ];
    }
}
