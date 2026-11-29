<?php

declare(strict_types=1);

namespace App\Providers;

use App\Listeners\SendWelcomeMessage;
use App\Models\User;
use Elastic\Elasticsearch\Client;
use Elastic\Elasticsearch\ClientBuilder;
use GuzzleHttp\Client as HttpClient;
use Illuminate\Auth\Events\Verified;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->singleton(Client::class, static function (): Client {
            $builder = ClientBuilder::create()
                ->setHosts([(string)config('elasticsearch.host')])
                ->setHttpClient(new HttpClient([
                    'timeout' => (int)config('elasticsearch.timeout'),
                    'connect_timeout' => 2,
                ]));

            if (config('elasticsearch.api_key')) {
                $builder->setApiKey((string)config('elasticsearch.api_key'));
            }

            return $builder->build();
        });
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Регистрируем шлюз 'admin-panel'
        Gate::define('admin-panel', function (User $user) {
            // Метод hasRole проверит, есть ли у юзера роль со slug = 'admin'
            return $user->hasRole('admin');
        });

        // СВЯЗЫВАЕМ СОБЫТИЕ УСПЕШНОЙ ВЕРИФИКАЦИИ СО СЛУШАТЕЛЕМ ПРИВЕТСТВИЯ
        Event::listen(
            Verified::class,
            SendWelcomeMessage::class
        );
    }
}
