<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\MedicineResource;
use App\Models\Medicine;
use App\Models\MedicineVariant;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class MedicineController extends Controller
{
    /**
     * Display a listing of medicines.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Medicine::with(['variants.batches']);

        // Search by name or generic name
        if ($request->has('search')) {
            $search = $request->input('search');
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('generic_name', 'like', "%{$search}%");
            });
        }

        // Filter by category
        if ($request->has('category')) {
            $query->where('category', $request->input('category'));
        }

        // Filter by manufacturer
        if ($request->has('manufacturer')) {
            $query->where('manufacturer', $request->input('manufacturer'));
        }

        $perPage = $request->input('per_page', 15);
        $medicines = $query->latest()->paginate($perPage);

        return response()->json([
            'success' => true,
            'data' => MedicineResource::collection($medicines),
            'meta' => [
                'current_page' => $medicines->currentPage(),
                'last_page' => $medicines->lastPage(),
                'per_page' => $medicines->perPage(),
                'total' => $medicines->total(),
            ],
        ]);
    }

    /**
     * Store a newly created medicine with variants.
     */
    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'generic_name' => 'nullable|string|max:255',
            'manufacturer' => 'nullable|string|max:255',
            'category' => 'nullable|string|max:255',
            'description' => 'nullable|string',
            'variants' => 'required|array|min:1',
            'variants.*.strength_amount' => 'required|numeric|min:0',
            'variants.*.strength_unit' => 'required|string|max:20',
            'variants.*.form' => 'required|string|max:50',
            'variants.*.price' => 'required|numeric|min:0',
            'variants.*.packaging' => 'nullable|string|max:255',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            DB::beginTransaction();

            // Create medicine
            $medicine = Medicine::create([
                'name' => $request->input('name'),
                'generic_name' => $request->input('generic_name'),
                'manufacturer' => $request->input('manufacturer'),
                'category' => $request->input('category'),
                'description' => $request->input('description'),
            ]);

            // Create variants
            foreach ($request->input('variants') as $variantData) {
                $medicine->variants()->create([
                    'strength_amount' => $variantData['strength_amount'],
                    'strength_unit' => $variantData['strength_unit'],
                    'form' => $variantData['form'],
                    'price' => $variantData['price'],
                    'packaging' => $variantData['packaging'] ?? null,
                ]);
            }

            DB::commit();

            // Load relationships for response
            $medicine->load(['variants.batches']);

            return response()->json([
                'success' => true,
                'message' => 'Medicine created successfully',
                'data' => new MedicineResource($medicine),
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'success' => false,
                'message' => 'Failed to create medicine',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Display the specified medicine.
     */
    public function show(string $id): JsonResponse
    {
        $medicine = Medicine::with(['variants.batches'])->find($id);

        if (!$medicine) {
            return response()->json([
                'success' => false,
                'message' => 'Medicine not found',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => new MedicineResource($medicine),
        ]);
    }

    /**
     * Update the specified medicine.
     */
    public function update(Request $request, string $id): JsonResponse
    {
        $medicine = Medicine::find($id);

        if (!$medicine) {
            return response()->json([
                'success' => false,
                'message' => 'Medicine not found',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:255',
            'generic_name' => 'nullable|string|max:255',
            'manufacturer' => 'nullable|string|max:255',
            'category' => 'nullable|string|max:255',
            'description' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            $medicine->update($request->only([
                'name',
                'generic_name',
                'manufacturer',
                'category',
                'description',
            ]));

            $medicine->load(['variants.batches']);

            return response()->json([
                'success' => true,
                'message' => 'Medicine updated successfully',
                'data' => new MedicineResource($medicine),
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to update medicine',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Remove the specified medicine.
     */
    public function destroy(string $id): JsonResponse
    {
        $medicine = Medicine::find($id);

        if (!$medicine) {
            return response()->json([
                'success' => false,
                'message' => 'Medicine not found',
            ], 404);
        }

        try {
            $medicine->delete();

            return response()->json([
                'success' => true,
                'message' => 'Medicine deleted successfully',
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to delete medicine',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get all categories.
     */
    public function categories(): JsonResponse
    {
        $categories = Medicine::whereNotNull('category')
            ->distinct()
            ->pluck('category');

        return response()->json([
            'success' => true,
            'data' => $categories,
        ]);
    }

    /**
     * Get all manufacturers.
     */
    public function manufacturers(): JsonResponse
    {
        $manufacturers = Medicine::whereNotNull('manufacturer')
            ->distinct()
            ->pluck('manufacturer');

        return response()->json([
            'success' => true,
            'data' => $manufacturers,
        ]);
    }
}
