<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\Models\Product;
use App\Services\ProductSearchService;
use Illuminate\Console\Command;
use Throwable;

final class IndexProductCommand extends Command
{
    protected $signature = 'products:index {id : ID товара для индексации}';

    protected $description = 'Индексация одного товара в Elasticsearch по ID';

    public function handle(ProductSearchService $searchService): int
    {
        $id = (int) $this->argument('id');
        $product = Product::query()->find($id);

        if ($product === null) {
            $this->error("Товар с ID {$id} не найден.");

            return self::FAILURE;
        }

        try {
            $searchService->index($product);
            $this->info("Товар #{$product->id} ({$product->name}) проиндексирован.");

            return self::SUCCESS;
        } catch (Throwable $e) {
            $this->error("Ошибка индексации товара #{$id}: {$e->getMessage()}");

            return self::FAILURE;
        }
    }
}
