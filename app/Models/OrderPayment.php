<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Carbon;

/**
 * @property int $id
 * @property int $order_id
 * @property string $provider
 * @property string $status
 * @property float $amount
 * @property string $currency
 * @property string|null $external_payment_id
 * @property string $idempotence_key
 * @property string|null $confirmation_url
 * @property array<string| mixed>|null $request_payload
 * @property array<string| mixed>|null $response_payload
 * @property Carbon|null $paid_at
 * @property Carbon|null $canceled_at
 * @property string|null $error_message
 * @property Carbon|null $created_at
 * @property Carbon|null $updated_at
 *
 * @property-read Order $order
 * @property-read PaymentReceipt|null $receipt
 */

class OrderPayment extends Model
{
    protected $fillable = [
        'order_id',
        'provider',
        'status',
        'amount',
        'currency',
        'external_payment_id',
        'idempotence_key',
        'confirmation_url',
        'request_payload',
        'response_payload',
        'paid_at',
        'canceled_at',
        'error_message',
    ];

    /**
     * Автоматическое приведение типов для JSON-логов и дат.
     */
    protected $casts = [
        'request_payload' => 'array',
        'response_payload' => 'array',
        'paid_at' => 'datetime',
        'canceled_at' => 'datetime',
    ];

    /**
     * Связь с заказом (каждый платеж принадлежит конкретному заказу)
     * @return BelongsTo<\App\Models\Order, $this>
     */
    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    /**
     * @return HasOne<\App\Models\PaymentReceipt, $this>
     */
    public function receipt(): HasOne
    {
        return $this->hasOne(PaymentReceipt::class, 'order_payment_id');
    }
}
