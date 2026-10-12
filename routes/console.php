<?php

declare(strict_types=1);

use App\Jobs\GenerateSalesReportsJob;
use App\Services\SalesReportService;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Schedule::job(new GenerateSalesReportsJob())
    ->everyTwoMinutes()
    ->withoutOverlapping(2);

Artisan::command('reports:sales', function (SalesReportService $reportService) {
    $this->info('🚀 Запуск ручного пересчета финансовых отчетов...');

    $reportService->refreshRecentReports();

    $this->info('✅ Финансовые отчеты за последние 7 дней успешно обновлены в daily_sales_reports!');
})->purpose('Принудительный ручной пересчет финансовых отчетов ЮKassa за последние 7 дней');
