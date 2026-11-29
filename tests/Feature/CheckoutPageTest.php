<?php

declare(strict_types=1);

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class CheckoutPageTest extends TestCase
{
    use DatabaseTransactions;

    /**
     * Сценарий 1: Гость пытается открыть список заказов.
     * Поведение: Система перенаправляет его на страницу входа.
     */
    public function test_guest_cannot_open_orders_page(): void
    {
        $response = $this->get('/orders');

        $response->assertRedirect('/login');
    }

    /**
     * Сценарий 2: Авторизованный пользователь пытается открыть список заказов.
     * Поведение: Приложение успешно отдает страницу (статус 200).
     */
    public function test_authenticated_user_can_open_orders_page(): void
    {
        /** @var User $user */
        $user = User::factory()->create();

        $response = $this->actingAs($user)->get('/orders');

        $response->assertStatus(200);
    }
}
