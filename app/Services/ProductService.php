<?php

declare(strict_types=1);

namespace App\Services;

use App\DTOs\ProductFilterDto;
use App\Models\Product;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Pagination\LengthAwarePaginator as ConcretePaginator;
use Illuminate\Support\Facades\Cache;

class ProductService
{
    private const array PER_PAGE_OPTIONS = [10,25,50,100];
    private const string CATALOG_CACHE_VERSION_KEY = 'catalog:products:version';
    private const int CATALOG_CACHE_TTL = 600;

    public function __construct(
        private readonly ProductSearchService $search,
    ) {
    }

    public function invalidateCatalogCache(): void
    {
        if (! Cache::has(self::CATALOG_CACHE_VERSION_KEY)) {
            Cache::forever(self::CATALOG_CACHE_VERSION_KEY, 1);
        }

        Cache::increment(self::CATALOG_CACHE_VERSION_KEY);
    }

    private function catalogCacheVersion(): int
    {
        return (int) Cache::rememberForever(self::CATALOG_CACHE_VERSION_KEY, static fn (): int => 1);
    }

    /**
     * @return array<string, mixed>
     */
    private function filterCacheParameters(ProductFilterDto $dto, int $perPage, int $page, ?int $categoryId = null): array
    {
        return [
            'q' => $dto->q,
            'min_price' => $dto->minPrice,
            'max_price' => $dto->maxPrice,
            'in_stock' => $dto->inStock,
            'sort' => $dto->sort,
            'per_page' => $perPage,
            'page' => $page,
            'category_id' => $categoryId,
        ];
    }

    /**
     * @param array<string, mixed> $parameters
     */
    private function catalogCacheKey(string $scope, array $parameters): string
    {
        return sprintf(
            'products:catalog:es-v1:v%d:%s:%s',
            $this->catalogCacheVersion(),
            $scope,
            hash('sha256', json_encode($parameters, JSON_THROW_ON_ERROR)),
        );
    }

    public function getProductPageData(Product $product): Product
    {
        return $product;
    }

    /**
     * @param ProductFilterDto $dto
     * @return LengthAwarePaginator<int, Product>
     */
    public function getProducts(ProductFilterDto $dto): LengthAwarePaginator
    {
        $perPage = in_array($dto->perPage, self::PER_PAGE_OPTIONS, true)
            ? $dto->perPage
            : 10;
        $page = request()->integer('page', 1);
        $cacheKey = $this->catalogCacheKey('list', $this->filterCacheParameters($dto, $perPage, $page));

        $cached = Cache::remember($cacheKey, self::CATALOG_CACHE_TTL, function () use ($dto, $perPage, $page): array {
            if ($dto->q !== null && trim($dto->q) !== '') {
                $paginator = $this->search->search($dto, $perPage, null, $page);

                return [
                        'items' => array_map(static fn (Product $product): array => $product->getAttributes(), $paginator->items()),
                        'total' => $paginator->total(),
                    ];
            }

            $query = Product::query();

            if ($dto->minPrice !== null) {
                $query->where('price', '>=', $dto->minPrice);
            }

            if ($dto->maxPrice !== null) {
                $query->where('price', '<=', $dto->maxPrice);
            }

            if ($dto->inStock) {
                $query->where('stock', '>', 0);
            }

            switch ($dto->sort) {
                case 'price_asc':
                    $query->orderBy('price', 'asc');
                    break;
                case 'price_desc':
                    $query->orderBy('price', 'desc');
                    break;
                case 'name_asc':
                    $query->orderBy('name', 'asc');
                    break;
                case 'name_desc':
                    $query->orderBy('name', 'desc');
                    break;
                case 'stock_asc':
                    $query->orderBy('stock', 'asc');
                    break;
                case 'stock_desc':
                    $query->orderBy('stock', 'desc');
                    break;
                case 'new':
                default:
                    $query->orderByDesc('created_at');
                    break;
            }

            $query->orderByDesc('id');

            $paginator = $query->paginate($perPage, ['*'], 'page', $page);

            return [
                'items' => array_map(static fn (Product $product): array => $product->getAttributes(), $paginator->items()),
                'total' => $paginator->total(),
            ];
        });

        $models = Product::hydrate($cached['items']);

        return (new ConcretePaginator(
            $models,
            $cached['total'],
            $perPage,
            $page,
            ['path' => request()->url()]
        ))->withQueryString();
    }

    public function getMaxProductPrice(): int
    {
        return (int) (Product::query()->max('price') ?? 0);
    }

    /**
     * @param int $categoryId
     * @param ProductFilterDto $dto
     * @return LengthAwarePaginator<int, Product>
     */
    public function getProductsByCategoryId(int $categoryId, ProductFilterDto $dto): LengthAwarePaginator
    {
        $perPage = $dto->perPage;
        $page = request()->integer('page', 1);
        $cacheKey = $this->catalogCacheKey('category', $this->filterCacheParameters($dto, $perPage, $page, $categoryId));

        $cached = Cache::remember($cacheKey, self::CATALOG_CACHE_TTL, function () use ($categoryId, $dto, $perPage, $page): array {
            if ($dto->q !== null && trim($dto->q) !== '') {
                $paginator = $this->search->search($dto, $perPage, $categoryId, $page);

                return [
                    'items' => array_map(static fn (Product $product): array => $product->getAttributes(), $paginator->items()),
                    'total' => $paginator->total(),
                ];
            }

            $query = Product::query()
                ->where('category_id', $categoryId)
                ->with('category');

            if ($dto->minPrice !== null) {
                $query->where('price', '>=', $dto->minPrice);
            }

            if ($dto->maxPrice !== null) {
                $query->where('price', '<=', $dto->maxPrice);
            }

            if ($dto->inStock) {
                $query->where('stock', '>', 0);
            }

            switch ($dto->sort) {
                case 'price_asc':
                    $query->orderBy('price', 'asc');
                    break;
                case 'price_desc':
                    $query->orderBy('price', 'desc');
                    break;
                case 'name_asc':
                    $query->orderBy('name', 'asc');
                    break;
                case 'name_desc':
                    $query->orderBy('name', 'desc');
                    break;
                case 'stock_asc':
                    $query->orderBy('stock', 'asc');
                    break;
                case 'stock_desc':
                    $query->orderBy('stock', 'desc');
                    break;
                case 'new':
                default:
                    $query->orderByDesc('created_at');
                    break;
            }

            $query->orderByDesc('id');

            $paginator = $query->paginate($perPage, ['*'], 'page', $page);

            return [
                'items' => array_map(static fn (Product $product): array => $product->getAttributes(), $paginator->items()),
                'total' => $paginator->total(),
            ];
        });

        $models = Product::hydrate($cached['items']);

        return (new ConcretePaginator(
            $models,
            $cached['total'],
            $perPage,
            $page,
            ['path' => request()->url()]
        ))->withQueryString();
    }
}
