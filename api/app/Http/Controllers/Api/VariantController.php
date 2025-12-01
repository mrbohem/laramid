<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\VariantResource;
use App\Models\MedicineVariant;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Validator;

class VariantController extends Controller
{
    /**
     * Update the specified variant.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $variant = MedicineVariant::find($id);

        if (!$variant) {
            return response()->json([
                'success' => false,
                'message' => 'Variant not found',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'strength_amount' => 'sometimes|required|numeric|min:0',
            'strength_unit' => 'sometimes|required|string|max:20',
            'form' => 'sometimes|required|string|max:50',
            'price' => 'sometimes|required|numeric|min:0',
            'packaging' => 'nullable|string|max:255',
            'is_active' => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            $variant->update($request->only([
                'strength_amount',
                'strength_unit',
                'form',
                'price',
                'packaging',
                'is_active',
            ]));

            $variant->load('batches');

            return response()->json([
                'success' => true,
                'message' => 'Variant updated successfully',
                'data' => new VariantResource($variant),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to update variant',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Remove the specified variant.
     */
    public function destroy(string $id): JsonResponse
    {
        $variant = MedicineVariant::find($id);

        if (!$variant) {
            return response()->json([
                'success' => false,
                'message' => 'Variant not found',
            ], 404);
        }

        try {
            $variant->delete();

            return response()->json([
                'success' => true,
                'message' => 'Variant deleted successfully',
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to delete variant',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}
