<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BatchResource extends JsonResource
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
            'batch_number' => $this->batch_number,
            'quantity' => $this->quantity,
            'quantity_sold' => $this->quantity_sold,
            'remaining_quantity' => $this->remaining_quantity,
            'expiry_date' => $this->expiry_date->format('Y-m-d'),
            'manufacturing_date' => $this->manufacturing_date?->format('Y-m-d'),
            'purchase_price' => $this->purchase_price,
            'notes' => $this->notes,
            'is_expired' => $this->is_expired,
            'days_until_expiry' => $this->days_until_expiry,
            'expiry_status' => $this->expiry_status,
            'created_at' => $this->created_at->toISOString(),
            'updated_at' => $this->updated_at->toISOString(),
        ];
    }
}
