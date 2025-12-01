<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\MedicineController;
use App\Http\Controllers\Api\BatchController;
use App\Http\Controllers\Api\VariantController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// Medicine Management Routes
Route::prefix('medicines')->group(function () {
    Route::get('/', [MedicineController::class, 'index']);
    Route::post('/', [MedicineController::class, 'store']);
    Route::get('/categories', [MedicineController::class, 'categories']);
    Route::get('/manufacturers', [MedicineController::class, 'manufacturers']);
    Route::get('/{id}', [MedicineController::class, 'show']);
    Route::put('/{id}', [MedicineController::class, 'update']);
    Route::delete('/{id}', [MedicineController::class, 'destroy']);
});

// Variant Management Routes
Route::prefix('variants')->group(function () {
    Route::put('/{id}', [VariantController::class, 'update']);
    Route::delete('/{id}', [VariantController::class, 'destroy']);
});

// Batch Management Routes
Route::prefix('batches')->group(function () {
    Route::get('/expiring', [BatchController::class, 'expiring']);
    Route::put('/{id}', [BatchController::class, 'update']);
    Route::delete('/{id}', [BatchController::class, 'destroy']);
});

// Variant-specific batch routes
Route::prefix('variants/{variantId}/batches')->group(function () {
    Route::get('/', [BatchController::class, 'index']);
    Route::post('/', [BatchController::class, 'store']);
});
