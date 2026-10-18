<?php

declare(strict_types=1);

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UserStoreRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array{
     *     first_name: array<int, string>,
     *     last_name: array<int, string>,
     *     email: array<int, string>,
     *     role_id: array<int, string|\Illuminate\Validation\Rules\Exists>,
     *     status: array<int, string|\Illuminate\Validation\Rules\In>
     * }
     */
    public function rules(): array
    {
        return [
            'first_name' => ['required', 'string', 'max:255'],
            'last_name'  => ['required', 'string', 'max:255'],
            'email'      => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'role_id'    => ['required', 'integer', Rule::exists('roles', 'id')],
            'status'     => ['required', 'string', Rule::in(['active', 'blocked'])],
        ];
    }

    /**
     * Явно перебиваем возвращаемый тип для PHPStan уровня 7+.
     * Это гарантирует, что из реквеста выходит строго типизированная структура.
     *
     * @param null|string|array<int, string> $key
     * @param mixed $default
     * @return array{
     *     first_name: string,
     *     last_name: string,
     *     email: string,
     *     status: string,
     *     role_id: int
     * }
     */
    public function validated($key = null, $default = null): array
    {
        /** @var array{first_name: string, last_name: string, email: string, status: string, role_id: string|int} $validated */
        $validated = parent::validated($key, $default);

        return [
            'first_name' => $validated['first_name'],
            'last_name'  => $validated['last_name'],
            'email'      => $validated['email'],
            'status'     => $validated['status'],
            'role_id'    => (int) $validated['role_id'],
        ];
    }
}
