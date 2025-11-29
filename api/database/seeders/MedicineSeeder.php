<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Medicine;
use App\Models\MedicineVariant;
use App\Models\Batch;
use Carbon\Carbon;

class MedicineSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Medicine 1: Dolo (Paracetamol)
        $dolo = Medicine::create([
            'name' => 'Dolo',
            'generic_name' => 'Paracetamol',
            'manufacturer' => 'Micro Labs',
            'category' => 'Analgesic',
            'description' => 'Pain reliever and fever reducer',
        ]);

        $dolo650 = $dolo->variants()->create([
            'strength_amount' => 650,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 5.00,
            'packaging' => '15 tablets per strip',
        ]);

        $dolo650->batches()->create([
            'batch_number' => 'BATCH001',
            'quantity' => 100,
            'quantity_sold' => 20,
            'expiry_date' => Carbon::now()->addMonths(6),
            'manufacturing_date' => Carbon::now()->subMonths(3),
            'purchase_price' => 3.00,
        ]);

        $dolo500 = $dolo->variants()->create([
            'strength_amount' => 500,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 3.50,
            'packaging' => '10 tablets per strip',
        ]);

        $dolo500->batches()->create([
            'batch_number' => 'BATCH002',
            'quantity' => 200,
            'quantity_sold' => 50,
            'expiry_date' => Carbon::now()->addMonths(8),
            'manufacturing_date' => Carbon::now()->subMonths(2),
            'purchase_price' => 2.00,
        ]);

        // Medicine 2: Azithromycin
        $azithro = Medicine::create([
            'name' => 'Azithral',
            'generic_name' => 'Azithromycin',
            'manufacturer' => 'Alembic Pharmaceuticals',
            'category' => 'Antibiotic',
            'description' => 'Macrolide antibiotic for bacterial infections',
        ]);

        $azithro500 = $azithro->variants()->create([
            'strength_amount' => 500,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 15.00,
            'packaging' => '3 tablets per strip',
        ]);

        $azithro500->batches()->create([
            'batch_number' => 'AZ001',
            'quantity' => 50,
            'quantity_sold' => 10,
            'expiry_date' => Carbon::now()->addDays(25), // Expiring soon
            'manufacturing_date' => Carbon::now()->subMonths(18),
            'purchase_price' => 10.00,
        ]);

        $azithro250 = $azithro->variants()->create([
            'strength_amount' => 250,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 8.00,
            'packaging' => '6 tablets per strip',
        ]);

        $azithro250->batches()->create([
            'batch_number' => 'AZ002',
            'quantity' => 75,
            'quantity_sold' => 15,
            'expiry_date' => Carbon::now()->addMonths(10),
            'manufacturing_date' => Carbon::now()->subMonths(4),
            'purchase_price' => 5.00,
        ]);

        // Medicine 3: Cetirizine
        $cetrizine = Medicine::create([
            'name' => 'Cetrizine',
            'generic_name' => 'Cetirizine Hydrochloride',
            'manufacturer' => 'Sun Pharma',
            'category' => 'Antihistamine',
            'description' => 'Antiallergic medication for allergic rhinitis and urticaria',
        ]);

        $cetrizine10 = $cetrizine->variants()->create([
            'strength_amount' => 10,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 2.00,
            'packaging' => '10 tablets per strip',
        ]);

        $cetrizine10->batches()->create([
            'batch_number' => 'CET001',
            'quantity' => 150,
            'quantity_sold' => 30,
            'expiry_date' => Carbon::now()->addYear(),
            'manufacturing_date' => Carbon::now()->subMonths(2),
            'purchase_price' => 1.00,
        ]);

        // Medicine 4: Crocin Syrup
        $crocinSyrup = Medicine::create([
            'name' => 'Crocin',
            'generic_name' => 'Paracetamol',
            'manufacturer' => 'GSK',
            'category' => 'Analgesic',
            'description' => 'Pediatric pain and fever relief',
        ]);

        $crocinSyrup120 = $crocinSyrup->variants()->create([
            'strength_amount' => 120,
            'strength_unit' => 'mg',
            'form' => 'Syrup',
            'price' => 45.00,
            'packaging' => '60ml bottle',
        ]);

        $crocinSyrup120->batches()->create([
            'batch_number' => 'CRO001',
            'quantity' => 30,
            'quantity_sold' => 5,
            'expiry_date' => Carbon::now()->addMonths(9),
            'manufacturing_date' => Carbon::now()->subMonths(3),
            'purchase_price' => 30.00,
        ]);

        $crocinTab = $crocinSyrup->variants()->create([
            'strength_amount' => 500,
            'strength_unit' => 'mg',
            'form' => 'Tablet',
            'price' => 4.00,
            'packaging' => '15 tablets per strip',
        ]);

        $crocinTab->batches()->create([
            'batch_number' => 'CRO002',
            'quantity' => 120,
            'quantity_sold' => 40,
            'expiry_date' => Carbon::now()->addMonths(7),
            'manufacturing_date' => Carbon::now()->subMonths(4),
            'purchase_price' => 2.50,
        ]);

        // Medicine 5: Vitamin D3
        $vitaminD = Medicine::create([
            'name' => 'D-Rise',
            'generic_name' => 'Cholecalciferol',
            'manufacturer' => 'Mankind Pharma',
            'category' => 'Vitamin Supplement',
            'description' => 'Vitamin D3 supplement for bone health',
        ]);

        $vitaminD60k = $vitaminD->variants()->create([
            'strength_amount' => 60000,
            'strength_unit' => 'IU',
            'form' => 'Capsule',
            'price' => 25.00,
            'packaging' => '4 capsules per strip',
        ]);

        $vitaminD60k->batches()->create([
            'batch_number' => 'VD001',
            'quantity' => 40,
            'quantity_sold' => 8,
            'expiry_date' => Carbon::now()->addMonths(15),
            'manufacturing_date' => Carbon::now()->subMonths(1),
            'purchase_price' => 18.00,
        ]);

        $this->command->info('✅ Created 5 medicines with multiple variants and batches');
        $this->command->info('📊 Total: 5 medicines, 9 variants, 9 batches');
    }
}
