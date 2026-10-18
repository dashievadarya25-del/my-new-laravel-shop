<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\DailySalesReport;
use App\Models\Order;
use Carbon\CarbonInterface;
use Illuminate\Support\Collection;

class SalesReportService
{
    private const REPORT_DAYS = 7;

    private const SUCCESSFUL_ORDER_STATUSES = [
        Order::STATUS_PAID,
        Order::STATUS_SHIPPED,
        Order::STATUS_COMPLETED,
    ];

    public function refreshRecentReports(): void
    {
        for ($daysAgo = 0; $daysAgo < self::REPORT_DAYS; $daysAgo++) {
            $date = now()->startOfDay()->subDays($daysAgo);
            $this->refreshReportForDate($date);
        }
    }

    /**
     * Пересчёт одного дня с безопасным вычислением среднего чека
     */
    public function refreshReportForDate(CarbonInterface $date): DailySalesReport
    {
        $startOfDay = $date->copy()->startOfDay();
        $endOfDay = $date->copy()->endOfDay();

        $ordersQuery = Order::query()->whereBetween('created_at', [$startOfDay, $endOfDay]);

        $ordersCount   = (int) (clone $ordersQuery)->count();
        $salesCount    = (int) (clone $ordersQuery)->whereIn('status', self::SUCCESSFUL_ORDER_STATUSES)->count();
        $canceledCount = (int) (clone $ordersQuery)->where('status', Order::STATUS_CANCELED)->count();
        $revenue       = (float) (clone $ordersQuery)->whereIn('status', self::SUCCESSFUL_ORDER_STATUSES)->sum('total');

        $pendingCount  = (int) (clone $ordersQuery)->where('status', Order::STATUS_PENDING)->count();

        $averageOrderValue = $salesCount > 0 ? ($revenue / $salesCount) : 0.00;

        return DailySalesReport::query()->updateOrCreate(
            ['report_date' => $date->toDateString()],
            [
                'orders_count'        => $ordersCount,
                'sales_count'         => $salesCount,
                'pending_count'       => $pendingCount,
                'revenue'             => $revenue,
                'average_order_value' => $averageOrderValue,
                'canceled_count'      => $canceledCount,
                'calculated_at'       => now(),
            ]
        );
    }

    /**
     * @return Collection<int, DailySalesReport>
     */
    public function getRecentReports(): Collection
    {
        return DailySalesReport::query()
            ->whereDate('report_date', '>=', now()->subDays(self::REPORT_DAYS - 1)->toDateString())
            ->orderBy('report_date')
            ->get();
    }

    /**
     * Формирование общего отчёта для Dashboard с расчётом сквозного среднего чека за 7 дней
     *
     * @return array{
     *     orders_count: int|float,
     *     sales_count: int,
     *     pending_count: int|float,
     *     revenue: float,
     *     average_order_value: float,
     *     canceled_count: int|float,
     *     daily_reports: \Illuminate\Support\Collection<int, \App\Models\DailySalesReport>,
     *     calculated_at: string|null
     * }
     */
    public function getDashboardReport(): array
    {
        $reports = $this->getRecentReports();

        $totalSales = (int) $reports->sum('sales_count');
        $totalRevenue = (float) $reports->sum(fn (DailySalesReport $report): float => (float) $report->revenue);

        $globalAverageOrderValue = $totalSales > 0 ? ($totalRevenue / $totalSales) : 0.00;

        return [
            'orders_count'        => $reports->sum('orders_count'),
            'sales_count'         => $totalSales,
            'pending_count'       => $reports->sum('pending_count'),
            'revenue'             => $totalRevenue,
            'average_order_value' => $globalAverageOrderValue,
            'canceled_count'      => $reports->sum('canceled_count'),
            'daily_reports'       => $reports,
            'calculated_at'       => $reports->max('calculated_at'),
        ];
    }
}
