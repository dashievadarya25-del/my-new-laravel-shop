@extends('layouts.app')

@section('title', 'Панель управления интернет-магазином')

@section('content')
    <div class="container py-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="h3 mb-1">Сводный дашборд (Последние 7 дней)</h1>
                @if($report['calculated_at'])
                    <span class="text-muted small">
                    🔄 Последнее фоновое обновление: {{ $report['calculated_at']->format('d.m.Y H:i:s') }}
                </span>
                @endif
            </div>
            <span class="text-muted small">
            Период: {{ \Illuminate\Support\Carbon::now()->subDays(6)->format('d.m.Y') }} — {{ \Illuminate\Support\Carbon::now()->format('d.m.Y') }}
        </span>
        </div>

        <!-- КАРТОЧКИ KPI МЕТРИК -->
        <div class="row g-3">
            <!-- 1. Всего заказов -->
            <div class="col">
                <div class="card shadow-sm border-0">
                    <div class="card-body">
                        <div class="text-muted small text-uppercase fw-semibold mb-1">Всего заказов</div>
                        <div class="fs-3 fw-bold text-dark">{{ $report['orders_count'] }}</div>
                    </div>
                </div>
            </div>

            <!-- 2. Ожидает оплаты (НОВАЯ КАРТОЧКА) -->
            <div class="col">
                <div class="card shadow-sm border-0">
                    <div class="card-body">
                        <div class="text-muted small text-uppercase fw-semibold mb-1">Ожидает оплаты</div>
                        <div class="fs-3 fw-bold text-warning">{{ $report['pending_count'] }}</div>
                    </div>
                </div>
            </div>

            <!-- 3. Успешных продаж -->
            <div class="col">
                <div class="card shadow-sm border-0">
                    <div class="card-body">
                        <div class="text-muted small text-uppercase fw-semibold mb-1">Успешных продаж</div>
                        <div class="fs-3 fw-bold text-success">{{ $report['sales_count'] }}</div>
                    </div>
                </div>
            </div>

            <!-- 4. Средний чек -->
            <div class="col">
                <div class="card shadow-sm border-0">
                    <div class="card-body">
                        <div class="text-muted small text-uppercase fw-semibold mb-1">Средний чек (7 дн.)</div>
                        <div class="fs-3 fw-bold text-primary">{{ number_format($report['average_order_value'], 2, ',', ' ') }} ₽</div>
                    </div>
                </div>
            </div>

            <!-- 5. Отменено -->
            <div class="col">
                <div class="card shadow-sm border-0">
                    <div class="card-body">
                        <div class="text-muted small text-uppercase fw-semibold mb-1">Отменено</div>
                        <div class="fs-3 fw-bold text-danger">{{ $report['canceled_count'] }}</div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4 mt-2">
            <!-- ТАБЛИЦА ПРОДАЖ ПО КАЖДОМУ ДНЮ -->
            <div class="col-lg-9">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-dark text-white fw-bold py-3 small">
                        📊 Подробная детализация по дням
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-striped align-middle mb-0 small">
                                <thead class="table-light">
                                <tr>
                                    <th class="ps-4">Дата</th>
                                    <th>Заказов</th>
                                    <th>Ожидает</th>
                                    <th>Продаж</th>
                                    <th>Выручка</th>
                                    <th>Ср. чек</th>
                                    <th>Отменено</th>
                                    <th class="pe-4">Пересчитано</th>
                                </tr>
                                </thead>

                                <tbody>
                                @forelse($report['daily_reports'] as $dailyReport)
                                    <tr @if($dailyReport->report_date->isToday()) class="table-info fw-semibold" @endif>
                                        <td class="ps-4 fw-semibold">
                                            {{ $dailyReport->report_date->format('d.m.Y') }}
                                        </td>

                                        <td>
                                            {{ $dailyReport->orders_count }}
                                        </td>
                                        <td class="{{ $dailyReport->pending_count > 0 ? 'text-warning fw-semibold' : 'text-muted' }}">
                                            {{ $dailyReport->pending_count }}
                                        </td>

                                        <td>
                                            <span class="badge {{ $dailyReport->sales_count > 0 ? 'bg-success' : 'bg-secondary' }}">
                                                {{ $dailyReport->sales_count }}
                                            </span>
                                        </td>

                                        <td class="fw-bold text-primary">
                                            {{ number_format((float) $dailyReport->revenue, 2, ',', ' ') }} ₽
                                        </td>
                                        <td class="fw-semibold text-info">
                                            {{ number_format((float) $dailyReport->average_order_value, 2, ',', ' ') }} ₽
                                        </td>
                                        <td class="{{ $dailyReport->canceled_count > 0 ? 'text-danger fw-semibold' : 'text-muted' }}">
                                            {{ $dailyReport->canceled_count }}
                                        </td>

                                        <td class="text-muted pe-4">
                                            {{ $dailyReport->calculated_at?->format('d.m.Y H:i') ?? '—' }}
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="7" class="text-center text-muted py-5">
                                            <div class="mb-2 fs-4">📭</div>
                                            Отчёты ещё не сформированы.<br>
                                            Запустите <code class="bg-light p-1 rounded text-danger">php artisan schedule:work</code> и queue worker.
                                        </td>
                                    </tr>
                                @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- НАВИГАЦИОННОЕ МЕНЮ АДМИНКИ -->
            <div class="col-lg-3">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-secondary text-white fw-bold py-3 small">
                        🛠 Меню администрирования
                    </div>
                    <div class="card-body p-2">
                        <div class="list-group list-group-flush small">
                            <a href="{{ route('admin.orders.index') }}" class="list-group-item list-group-item-action py-3 d-flex justify-content-between align-items-center">
                                <span>🛒 Управление заказами</span>
                            </a>
                            <a href="{{ route('admin.products.index') }}" class="list-group-item list-group-item-action py-3 d-flex justify-content-between align-items-center">
                                <span>📦 Управление товарами</span>
                            </a>
                            <a href="{{ route('admin.users.index') }}" class="list-group-item list-group-item-action py-3 d-flex justify-content-between align-items-center">
                                <span>👥 Управление пользователями</span>
                            </a>
                            <a href="{{ route('admin.payments.index') }}" class="list-group-item list-group-item-action py-3 d-flex justify-content-between align-items-center bg-light fw-bold text-primary">
                                <span>💳 Логи платежей ЮKassa</span>
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
@endsection
