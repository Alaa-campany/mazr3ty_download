import 'package:flutter/material.dart';

class PhoneDashboardMockup extends StatelessWidget {
  const PhoneDashboardMockup({super.key});

  static const Color green = Color(0xFF08734D);
  static const Color darkGreen = Color(0xFF064D38);
  static const Color background = Color(0xFFF8FAF9);
  static const Color primaryText = Color(0xFF202C28);
  static const Color muted = Color(0xFF9AA6A1);
  static const Color borderColor = Color(0xFFE8EEEB);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 316,
        height: 640,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF17241F),
          borderRadius: BorderRadius.circular(38),
          border: Border.all(color: const Color(0xFF334139), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: green.withValues(alpha: 0.20),
              blurRadius: 35,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(29),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              color: background,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildHeader(),
                          Transform.translate(
                            offset: const Offset(0, -42),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Column(
                                children: [
                                  _buildTotalCard(),
                                  const SizedBox(height: 22),
                                  _buildSectionTitle('إضافة سريعة'),
                                  const SizedBox(height: 12),
                                  _buildQuickActions(),
                                  const SizedBox(height: 24),
                                  _buildSectionTitle('تفاصيل مصروفات التشغيل'),
                                  const SizedBox(height: 12),
                                  _buildExpensesCard(),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomNavigation(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 155,
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [green, darkGreen],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerIcon(Icons.notifications_none_rounded),
          const Spacer(),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'مرحباً بك',
                style: TextStyle(color: Colors.white70, fontSize: 10),
              ),
              SizedBox(height: 5),
              Text(
                'مزرعة الحاج علاء وأولاده',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const Spacer(),
          _headerIcon(Icons.set_meal_rounded),
        ],
      ),
    );
  }

  Widget _headerIcon(IconData icon) {
    return Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icon, color: Colors.white, size: 21),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'إجمالي مصروفات المزرعة',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ),
              _buildDateChip(),
            ],
          ),
          const SizedBox(height: 7),
          const Row(
            children: [
              Text(
                '109,500',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(width: 5),
              Text(
                'ج.م',
                style: TextStyle(
                  color: green,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(height: 1, color: borderColor),
          ),
          Row(
            children: [
              _buildSummaryItem(
                Icons.receipt_long_rounded,
                'مصروفات عادية',
                '16,600',
                const Color(0xFFFFF1DD),
              ),

              _buildVerticalDivider(),
              _buildSummaryItem(
                Icons.eco_outlined,
                'تكلفة السبله',
                '25,500',
                const Color(0xFFF3F0DD),
              ),
              _buildVerticalDivider(),
              _buildSummaryItem(
                Icons.pets_rounded,
                'تكلفة العلف',
                '67,400',
                const Color(0xFFE5F5EF),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6F0),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'منذ البداية',
            style: TextStyle(
              color: green,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 5),
          Icon(Icons.calendar_today_rounded, color: green, size: 13),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 68,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: borderColor,
    );
  }

  Widget _buildSummaryItem(
    IconData icon,
    String label,
    String value,
    Color iconBackground,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: green, size: 19),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 9),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value ج.م',
              style: const TextStyle(
                color: primaryText,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        title,
        style: const TextStyle(
          color: primaryText,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            Icons.pets_rounded,
            'شراء علف',
            'سجل فاتورة...',
            const Color(0xFFE7F5EF),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _buildActionCard(
            Icons.receipt_long_rounded,
            'إضافة مصروف',
            'سجل مصروف...',
            const Color(0xFFFFF0DC),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    IconData icon,
    String title,
    String subtitle,
    Color iconBackground,
  ) {
    return Container(
      height: 82,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: green, size: 20),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: primaryText,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 9),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, color: muted, size: 19),
        ],
      ),
    );
  }

  Widget _buildExpensesCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF8F2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إجمالي المصروفات العادية',
                      style: TextStyle(color: muted, fontSize: 10),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '16,600 ج.م',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.chevron_left_rounded, color: green, size: 25),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _buildExpenseRow(
            Icons.local_gas_station_rounded,
            'جاز',
            '7,600 ج.م',
            0.46,
            const Color(0xFFD99527),
            const Color(0xFFFFF2DF),
          ),
          _buildExpenseRow(
            Icons.build_rounded,
            'إصلاح',
            '200 ج.م',
            0.01,
            const Color(0xFF4387C9),
            const Color(0xFFE8F2FB),
          ),
          _buildExpenseRow(
            Icons.more_horiz_rounded,
            'مصاريف أخرى',
            '8,800 ج.م',
            0.53,
            const Color(0xFF9061C6),
            const Color(0xFFF1EAF9),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseRow(
    IconData icon,
    String title,
    String amount,
    double progress,
    Color color,
    Color iconBackground,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: primaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE9EFEC),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Text(
            amount,
            style: const TextStyle(
              color: primaryText,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 62,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MockupNavItem(Icons.bar_chart_rounded, 'التقارير'),
          _MockupNavItem(Icons.eco_outlined, 'السبله'),
          _MockupNavItem(Icons.savings_outlined, 'العلف'),
          _MockupNavItem(Icons.receipt_long_rounded, 'المصروفات'),
          _MockupNavItem(Icons.home_rounded, 'الرئيسية', active: true),
        ],
      ),
    );
  }
}

class _MockupNavItem extends StatelessWidget {
  const _MockupNavItem(this.icon, this.label, {this.active = false});

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 19,
          color: active ? PhoneDashboardMockup.green : const Color(0xFF89958F),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            color:
                active ? PhoneDashboardMockup.green : const Color(0xFF89958F),
            fontSize: 8.5,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
