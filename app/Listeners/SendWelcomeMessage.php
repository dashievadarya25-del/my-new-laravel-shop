<?php

declare(strict_types=1);

namespace App\Listeners;

use App\Jobs\SendWelcomeAfterVerificationJob;
use App\Models\User;
use Illuminate\Auth\Events\Verified;

class SendWelcomeMessage
{
    /**
     * Обработка события успешной верификации email.
     */
    public function handle(Verified $event): void
    {
        $user = $event->user;

        if ($user instanceof User) {
            SendWelcomeAfterVerificationJob::dispatch($user->id);
        }
    }
}
