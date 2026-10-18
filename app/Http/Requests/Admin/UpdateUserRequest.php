<?php

declare(strict_types=1);

namespace App\Http\Requests\Admin;

use App\Models\User;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateUserRequest extends FormRequest
{
    public function authorize(): bool
    {
        /** @var \App\Models\User|null $user */
        $user = auth()->user();
        return $user !== null && $user->hasRole('admin');
    }

    /**
     * @return array{
     *     first_name: array<int, string>,
     *     last_name: array<int, string>,
     *     email: array<int, string|\Illuminate\Validation\Rules\Unique>,
     *     phone: array<int, string>,
     *     status: array<int, string|\Illuminate\Validation\Rules\In>,
     *     role_id: array<int, string>,
     *     password: array<int, string>
     * }
     */
    public function rules(): array
    {
        $user = $this->route('user');

        $userId = ($user instanceof User) ? $user->id : null;

        return [
            'first_name' => ['required', 'string', 'max:255'],
            'last_name' => ['required', 'string', 'max:255'],

            'email' => [
                'required',
                'string',
                'email',
                'max:255',
                Rule::unique('users')->ignore($userId),
            ],

            'phone' => ['nullable', 'string', 'max:20'],
            'status' => ['required', 'string', Rule::in(['active', 'blocked'])],
            'role_id' => ['required', 'exists:roles,id'],
            'password' => ['nullable', 'string', 'min:8', 'confirmed'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'email.unique' => 'Этот email уже занят другим пользователем.',
            'role_id.exists' => 'Выбранная роль не существует в системе.',
            'status.in' => 'Допустимые статусы: только active или blocked.',
            'password.confirmed' => 'Введенные пароли не совпадают.',
        ];
    }
}
