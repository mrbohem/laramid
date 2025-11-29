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
        Schema::create('batches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('medicine_variant_id')->constrained('medicine_variants')->onDelete('cascade');
            $table->string('batch_number')->index();
            $table->integer('quantity')->default(0);
            $table->integer('quantity_sold')->default(0);
            $table->date('expiry_date');
            $table->date('manufacturing_date')->nullable();
            $table->decimal('purchase_price', 10, 2)->nullable();
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->softDeletes();

            // Ensure unique batch number per variant
            $table->unique(['medicine_variant_id', 'batch_number'], 'unique_batch');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('batches');
    }
};
