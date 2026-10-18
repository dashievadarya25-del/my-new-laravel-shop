<?php

declare(strict_types=1);

namespace App\Jobs;

use App\Services\SalesReportService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class GenerateSalesReportsJob implements ShouldQueue
{
    use Queueable;

    public int $tries = 3;

    /**
     * Интервалы времени (в секундах) перед повторными попытками выполнения задачи.
     *
     * @var array<int>
     */
    public array $backoff = [
        30,
        60,
        120,
    ];

    public function __construct()
    {
        $this->onQueue('orders.reports.sales');
    }

    public function handle(
        SalesReportService $salesReportService
    ): void {
        $salesReportService->refreshRecentReports();
    }
}
