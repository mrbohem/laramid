<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\BatchResource;
use App\Models\Batch;
use App\Models\MedicineVariant;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;

class BatchController extends Controller
{
    /**
     * Display batches for a specific variant.
     */
    public function index(string $variantId): JsonResponse
    {
        $variant = MedicineVariant::find($variantId);

        if (!$variant) {
            return response()->json([
                'success' => false,
                'message' => 'Variant not found',
            ], 404);
        }

        $batches = $variant->batches()->latest()->get();

        return response()->json([
            'success' => true,
            'data' => BatchResource::collection($batches),
        ]);
    }

    /**
     * Store a new batch for a variant.
     */
    public function store(Request $request, string $variantId): JsonResponse
    {
        $variant = MedicineVariant::find($variantId);

        if (!$variant) {
            return response()->json([
                'success' => false,
                'message' => 'Variant not found',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'batch_number' => 'required|string|max:255',
            'quantity' => 'required|integer|min:0',
            'expiry_date' => 'required|date|after:today',
            'manufacturing_date' => 'nullable|date|before_or_equal:today',
            'purchase_price' => 'nullable|numeric|min:0',
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        // Check for duplicate batch number
        $exists = $variant->batches()
            ->where('batch_number', $request->input('batch_number'))
            ->exists();

        if ($exists) {
            return response()->json([
                'success' => false,
                'message' => 'Batch number already exists for this variant',
            ], 422);
        }

        try {
            $batch = $variant->batches()->create([
                'batch_number' => $request->input('batch_number'),
                'quantity' => $request->input('quantity'),
                'expiry_date' => $request->input('expiry_date'),
                'manufacturing_date' => $request->input('manufacturing_date'),
                'purchase_price' => $request->input('purchase_price'),
                'notes' => $request->input('notes'),
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Batch created successfully',
                'data' => new BatchResource($batch),
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to create batch',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Update a batch.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $batch = Batch::find($id);

        if (!$batch) {
            return response()->json([
                'success' => false,
                'message' => 'Batch not found',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'quantity' => 'sometimes|required|integer|min:0',
            'quantity_sold' => 'sometimes|required|integer|min:0',
            'expiry_date' => 'sometimes|required|date',
            'manufacturing_date' => 'nullable|date',
            'purchase_price' => 'nullable|numeric|min:0',
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            $batch->update($request->only([
                'quantity',
                'quantity_sold',
                'expiry_date',
                'manufacturing_date',
                'purchase_price',
                'notes',
            ]));

            return response()->json([
                'success' => true,
                'message' => 'Batch updated successfully',
                'data' => new BatchResource($batch),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to update batch',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Delete a batch.
     */
    public function destroy(string $id): JsonResponse
    {
        $batch = Batch::find($id);

        if (!$batch) {
            return response()->json([
                'success' => false,
                'message' => 'Batch not found',
            ], 404);
        }

        try {
            $batch->delete();

            return response()->json([
                'success' => true,
                'message' => 'Batch deleted successfully',
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to delete batch',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get expiring batches.
     */
    public function expiring(Request $request): JsonResponse
    {
        $days = $request->input('days', 30);

        $batches = Batch::with(['variant.medicine'])
            ->expiringSoon($days)
            ->get();

        return response()->json([
            'success' => true,
            'data' => BatchResource::collection($batches),
        ]);
    }
}
