<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Medicine extends Model
{
    use HasFactory, SoftDeletes;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'name',
        'generic_name',
        'manufacturer',
        'category',
        'description',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    /**
     * Get the variants for the medicine.
     */
    public function variants(): HasMany
    {
        return $this->hasMany(MedicineVariant::class);
    }

    /**
     * Get active variants only.
     */
    public function activeVariants(): HasMany
    {
        return $this->hasMany(MedicineVariant::class)->where('is_active', true);
    }

    /**
     * Get total stock across all variants.
     */
    public function getTotalStockAttribute(): int
    {
        return $this->variants->sum(function ($variant) {
            return $variant->batches->sum('quantity');
        });
    }
}
