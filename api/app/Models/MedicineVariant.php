<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class MedicineVariant extends Model
{
    use HasFactory, SoftDeletes;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'medicine_id',
        'strength_amount',
        'strength_unit',
        'form',
        'price',
        'sku',
        'packaging',
        'is_active',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'strength_amount' => 'decimal:2',
        'price' => 'decimal:2',
        'is_active' => 'boolean',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    /**
     * Boot the model.
     */
    protected static function boot()
    {
        parent::boot();

        static::creating(function ($variant) {
            if (empty($variant->sku)) {
                $variant->sku = $variant->generateSku();
            }
        });
    }

    /**
     * Get the medicine that owns the variant.
     */
    public function medicine(): BelongsTo
    {
        return $this->belongsTo(Medicine::class);
    }

    /**
     * Get the batches for the variant.
     */
    public function batches(): HasMany
    {
        return $this->hasMany(Batch::class);
    }

    /**
     * Get active batches (not expired).
     */
    public function activeBatches(): HasMany
    {
        return $this->hasMany(Batch::class)
            ->where('expiry_date', '>', now())
            ->where('quantity', '>', 0);
    }

    /**
     * Generate SKU for the variant.
     */
    public function generateSku(): string
    {
        $medicineName = strtoupper(str_replace(' ', '', $this->medicine->name ?? 'MED'));
        $strength = $this->strength_amount . strtoupper($this->strength_unit);
        $form = strtoupper(substr($this->form, 0, 3));

        return "{$medicineName}-{$strength}-{$form}";
    }

    /**
     * Get display name for the variant.
     */
    public function getDisplayNameAttribute(): string
    {
        return "{$this->strength_amount}{$this->strength_unit} {$this->form}";
    }

    /**
     * Get total available stock.
     */
    public function getAvailableStockAttribute(): int
    {
        return $this->batches->sum(function ($batch) {
            return $batch->quantity - $batch->quantity_sold;
        });
    }
}
