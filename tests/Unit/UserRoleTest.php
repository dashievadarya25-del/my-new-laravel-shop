<?php

declare(strict_types=1);

namespace Tests\Unit;

use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class UserRoleTest extends TestCase
{
    use DatabaseTransactions;

    /**
     * Тестируем метод User::hasRole()
     */
    public function test_has_role_returns_true_if_user_has_the_role(): void
    {
        /** @var User $user */
        $user = User::factory()->create();

        $role = Role::firstOrCreate(
            ['slug' => 'admin'],
            ['name' => 'Administrator']
        );

        $user->roles()->attach($role);

        $this->assertTrue($user->hasRole('admin'));
        $this->assertFalse($user->hasRole('manager'));
    }
}
