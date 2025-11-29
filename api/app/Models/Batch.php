<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Carbon\Carbon;

class Batch extends Model
{
    use HasFactory, SoftDeletes;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'medicine_variant_id',
        'batch_number',
        'quantity',
        'quantity_sold',
        'expiry_date',
        'manufacturing_date',
        'purchase_price',
        'notes',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'quantity' => 'integer',
        'quantity_sold' => 'integer',
        'expiry_date' => 'date',
        'manufacturing_date' => 'date',
        'purchase_price' => 'decimal:2',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
        'deleted_at' => 'datetime',
    ];

    /**
     * Get the variant that owns the batch.
     */
    public function variant(): BelongsTo
    {
        return $this->belongsTo(MedicineVariant::class, 'medicine_variant_id');
    }

    /**
     * Check if batch is expired.
     */
    public function getIsExpiredAttribute(): bool
    {
        return $this->expiry_date < now();
    }

    /**
     * Get days until expiry.
     */
    public function getDaysUntilExpiryAttribute(): int
    {
        return now()->diffInDays($this->expiry_date, false);
    }

    /**
     * Get expiry status.
     */
    public function getExpiryStatusAttribute(): string
    {
        $days = $this->days_until_expiry;

        if ($days < 0) {
            return 'expired';
        } elseif ($days <= 30) {
            return 'expiring_soon';
        } elseif ($days <= 90) {
            return 'warning';
        }

        return 'good';
    }

    /**
     * Get remaining quantity.
     */
    public function getRemainingQuantityAttribute(): int
    {
        return max(0, $this->quantity - $this->quantity_sold);
    }

    /**
     * Scope to get non-expired batches.
     */
    public function scopeActive($query)
    {
        return $query->where('expiry_date', '>', now())
            ->whereRaw('quantity > quantity_sold');
    }

    /**
     * Scope to get expiring soon batches.
     */
    public function scopeExpiringSoon($query, int $days = 30)
    {
        return $query->whereBetween('expiry_date', [now(), now()->addDays($days)]);
    }
}
