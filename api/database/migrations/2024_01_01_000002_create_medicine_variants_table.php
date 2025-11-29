<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('medicine_variants', function (Blueprint $table) {
            $table->id();
            $table->foreignId('medicine_id')->constrained('medicines')->onDelete('cascade');
            $table->decimal('strength_amount', 10, 2);
            $table->string('strength_unit', 20); // mg, ml, g, etc.
            $table->string('form', 50); // Tablet, Capsule, Syrup, Injection, etc.
            $table->decimal('price', 10, 2)->default(0);
            $table->string('sku')->unique()->nullable();
            $table->string('packaging')->nullable(); // e.g., "10 tablets per strip"
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->softDeletes();

            // Ensure unique combination of medicine + strength + form
            $table->unique(['medicine_id', 'strength_amount', 'strength_unit', 'form'], 'unique_variant');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('medicine_variants');
    }
};
