<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DailySalesReport extends Model
{
    protected $fillable = [
        'report_date',
        'orders_count',
        'sales_count',
        'pending_count',
        'revenue',
        'average_order_value',
        'canceled_count',
        'calculated_at',
    ];

    protected function casts(): array
    {
        return [
            'report_date' => 'date',
            'revenue' => 'decimal:2',
            'average_order_value' => 'float',
            'calculated_at' => 'datetime',
        ];
    }
}
