import 'package:flutter/material.dart';
import '../models/fertilizer_models.dart';

/// Result screen for Rice Fertilizer Calculator (Hasil Kebutuhan Pupuk)
class FertilizerResultScreen extends StatelessWidget {
  final FertilizerCalculationResult result;

  const FertilizerResultScreen({
    super.key,
    required this.result,
  });

  String _formatDecimal(double val, [int decimals = 2]) {
    // If value is a clean whole number, format cleanly or keep requested decimals
    final formatted = val.toStringAsFixed(decimals);
    // Format with standard dot or localized comma
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final areaText = result.inputUnit == AreaUnit.hectare
        ? '${_formatDecimal(result.inputArea, 2)} ha'
        : '${_formatDecimal(result.inputArea, 2)} ekar (${_formatDecimal(result.normalizedHectares, 2)} ha)';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAF7),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF142018)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Hasil Kebutuhan Pupuk',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF142018),
            letterSpacing: -0.2,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Banner Card
                    _buildSummaryCard(areaText),

                    const SizedBox(height: 20),

                    // Section 1: Pure Nutrients
                    _buildSectionHeader('Kebutuhan Nutrisi Tanaman'),
                    const SizedBox(height: 10),
                    _buildNutrientsRow(),

                    const SizedBox(height: 24),

                    // Section 2: Physical Fertilizer Estimates
                    _buildSectionHeader('Estimasi Pupuk Tunggal'),
                    const SizedBox(height: 10),
                    _buildFertilizerCard(
                      name: 'Urea',
                      subtitle: 'Sumber Nitrogen (46% N)',
                      amountKg: result.ureaKg,
                      bags: result.ureaBags,
                      themeColor: const Color(0xFF0D631B),
                      lightColor: const Color(0xFFEDF8EF),
                      borderColor: const Color(0xFFBFE5C8),
                      icon: Icons.eco_rounded,
                    ),
                    const SizedBox(height: 12),
                    _buildFertilizerCard(
                      name: 'SP-36',
                      subtitle: 'Sumber Fosfat (36% P₂O₅)',
                      amountKg: result.sp36Kg,
                      bags: result.sp36Bags,
                      themeColor: const Color(0xFF0277BD),
                      lightColor: const Color(0xFFE1F5FE),
                      borderColor: const Color(0xFFB3E5FC),
                      icon: Icons.grain_rounded,
                    ),
                    const SizedBox(height: 12),
                    _buildFertilizerCard(
                      name: 'KCl',
                      subtitle: 'Sumber Kalium (60% K₂O)',
                      amountKg: result.kclKg,
                      bags: result.kclBags,
                      themeColor: const Color(0xFFE65100),
                      lightColor: const Color(0xFFFFF3E0),
                      borderColor: const Color(0xFFFFCC80),
                      icon: Icons.scatter_plot_rounded,
                    ),

                    const SizedBox(height: 24),

                    // Section 3: Educational Disclaimer
                    _buildDisclaimerCard(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Actions Bar
            _buildBottomActionBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: Color(0xFF142018),
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _buildSummaryCard(String areaText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8ECE7)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.04),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.landscape_rounded, color: Color(0xFF0D631B), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Luas Lahan Sawah',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF6C746E),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF8EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  areaText,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF0D631B),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFE8ECE7)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF6C746E)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${result.recommendationBasis.sourceLabel}: N ${_formatDecimal(result.recommendationBasis.nitrogenKgPerHa, 1)} kg/ha, P₂O₅ ${_formatDecimal(result.recommendationBasis.phosphateKgPerHa, 1)} kg/ha, K₂O ${_formatDecimal(result.recommendationBasis.potassiumKgPerHa, 1)} kg/ha',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF6C746E),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildNutrientMetricCard(
            label: 'Nitrogen (N)',
            symbol: 'N',
            amountKg: result.requiredNitrogenKg,
            accentColor: const Color(0xFF0D631B),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildNutrientMetricCard(
            label: 'Fosfat (P₂O₅)',
            symbol: 'P₂O₅',
            amountKg: result.requiredPhosphateKg,
            accentColor: const Color(0xFF0277BD),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildNutrientMetricCard(
            label: 'Kalium (K₂O)',
            symbol: 'K₂O',
            amountKg: result.requiredPotassiumKg,
            accentColor: const Color(0xFFE65100),
          ),
        ),
      ],
    );
  }

  Widget _buildNutrientMetricCard({
    required String label,
    required String symbol,
    required double amountKg,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECE7)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              symbol,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${_formatDecimal(amountKg, 2)} kg',
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF142018),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 10.5,
              color: Color(0xFF6C746E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilizerCard({
    required String name,
    required String subtitle,
    required double amountKg,
    required double bags,
    required Color themeColor,
    required Color lightColor,
    required Color borderColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(26, 28, 28, 0.03),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Fertilizer Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: lightColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: themeColor, size: 26),
          ),
          const SizedBox(width: 14),

          // Name and Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF142018),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11.5,
                    color: Color(0xFF6C746E),
                  ),
                ),
              ],
            ),
          ),

          // Amount & Bags
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatDecimal(amountKg, 2)} kg',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: themeColor,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '≈ ${_formatDecimal(bags, 2)} karung @50 kg',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 10.5,
                    color: themeColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8ECE7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.shield_outlined, size: 18, color: Color(0xFF6C746E)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hasil merupakan estimasi berdasarkan dosis yang digunakan pada kalkulator. Kebutuhan pupuk dapat berbeda sesuai kondisi tanah, varietas, fase pertumbuhan, hasil uji tanah, dan rekomendasi penyuluh setempat.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11.5,
                color: Color(0xFF6C746E),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8ECE7))),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFBFE5C8), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Hitung Ulang',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF0D631B),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Navigate back to HomeScreen safely
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D631B),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                'Selesai',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
