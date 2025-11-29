<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class VariantResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'medicine_id' => $this->medicine_id,
            'strength_amount' => $this->strength_amount,
            'strength_unit' => $this->strength_unit,
            'form' => $this->form,
            'price' => $this->price,
            'sku' => $this->sku,
            'packaging' => $this->packaging,
            'is_active' => $this->is_active,
            'display_name' => $this->display_name,
            'available_stock' => $this->available_stock,
            'batches' => BatchResource::collection($this->whenLoaded('batches')),
            'created_at' => $this->created_at->toISOString(),
            'updated_at' => $this->updated_at->toISOString(),
        ];
    }
}
