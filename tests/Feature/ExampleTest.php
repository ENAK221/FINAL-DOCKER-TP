<?php

namespace Tests\Feature;

// use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExampleTest extends TestCase
{
    /**
     * A basic test example.
     */
    public function test_the_application_returns_a_successful_response(): void
    {
        $response = $this->get('/');

        $response->assertStatus(200);
    }

    public function test_the_welcome_page_displays_the_configured_server_label(): void
    {
        config(['app.server_label' => 'Serveur 1']);

        $this->get('/')
            ->assertOk()
            ->assertSeeText('Serveur 1');
    }
}
