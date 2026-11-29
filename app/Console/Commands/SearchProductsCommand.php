<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\DTOs\ProductFilterDto;
use App\Services\ProductSearchService;
use Illuminate\Console\Command;

final class SearchProductsCommand extends Command
{
    protected $signature = 'products:search
        {query : Поисковый запрос}
        {--category= : ID категории}
        {--min-price= : Минимальная цена}
        {--max-price= : Максимальная цена}
        {--in-stock : Только в наличии}
        {--sort=relevance : Сортировка}
        {--per-page=10 : Количество на странице}
        {--page=1 : Номер страницы}';

    protected $description = 'Проверка поиска товаров через ProductSearchService::search()';

    public function handle(ProductSearchService $searchService): int
    {
        $dto = new ProductFilterDto(
            q: (string) $this->argument('query'),
            minPrice: $this->option('min-price') !== null ? (int) $this->option('min-price') : null,
            maxPrice: $this->option('max-price') !== null ? (int) $this->option('max-price') : null,
            inStock: (bool) $this->option('in-stock'),
            sort: (string) $this->option('sort'),
            perPage: (int) $this->option('per-page'),
        );

        $categoryId = $this->option('category') !== null ? (int) $this->option('category') : null;
        $page = (int) $this->option('page');

        $paginator = $searchService->search($dto, $dto->perPage, $categoryId, $page);

        $this->info("Total: {$paginator->total()} (на странице: {$paginator->count()})");

        $rows = $paginator->getCollection()->map(static fn ($product): array => [
            $product->id,
            $product->name,
            $product->sku,
            $product->price,
            $product->stock,
            $product->category_id,
        ])->all();

        $this->table(['ID', 'Название', 'SKU', 'Цена', 'Остаток', 'Категория'], $rows);

        return self::SUCCESS;
    }
}
