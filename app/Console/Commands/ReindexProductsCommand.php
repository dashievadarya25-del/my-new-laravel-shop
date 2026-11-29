<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\Services\ProductSearchService;
use Illuminate\Console\Command;
use Throwable;

final class ReindexProductsCommand extends Command
{
    protected $signature = 'products:reindex {--batch=500}';

    protected $description = 'Переиндексация товаров в Elasticsearch с переключением alias';

    public function handle(ProductSearchService $searchService): int
    {
        try {
            $count = $searchService->reindex((int) $this->option('batch'));
            $this->info("Проиндексировано товаров: {$count}. Поисковый alias переключён.");

            return self::SUCCESS;
        } catch (Throwable $e) {
            $this->error("Индексация не завершена: {$e->getMessage()}");

            return self::FAILURE;
        }
    }
}
