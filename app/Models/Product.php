<?php

declare(strict_types=1);

namespace App\Models;

use App\Observers\ProductObserver;
use Illuminate\Database\Eloquent\Attributes\ObservedBy;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[ObservedBy([ProductObserver::class])]
class Product extends Model
{
    /** @use HasFactory<\Database\Factories\ProductFactory> */
    use HasFactory;

    public const STATUS_ACTIVE = 'active';
    public const STATUS_INACTIVE = 'inactive';

    public const STATUSES = [
        self::STATUS_ACTIVE,
        self::STATUS_INACTIVE,
    ];

    protected $table = 'products';

    protected $fillable = [
        'name',
        'description',
        'price',
        'stock',
        'sku',
        'category_id',
    ];

    /**
     * Кастинг атрибутов для безопасной работы бизнес-логики корзины
     */
    protected $casts = [
        'stock' => 'integer',       // Гарантирует int для проверки остатков в SessionCartService
        'price' => 'decimal:2',     // Гарантирует string('0.00') для точных вычислений bcmath
    ];

    /**
     * Проверить, есть ли товар в наличии
     */
    public function hasStock(): bool
    {
        return $this->stock > 0;
    }

    /**
     * Проверить, доступно ли запрашиваемое количество
     */
    public function isStockAvailable(int $quantity): bool
    {
        return $this->stock >= $quantity;
    }

    /**
     * @return BelongsTo<\App\Models\Category, $this>
     */
    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }
}
