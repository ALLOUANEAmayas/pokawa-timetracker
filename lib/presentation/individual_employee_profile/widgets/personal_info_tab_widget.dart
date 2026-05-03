import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PersonalInfoTabWidget extends StatelessWidget {
  final Map<String, dynamic> employee;
  final bool isOwnerView;

  const PersonalInfoTabWidget({
    Key? key,
    required this.employee,
    required this.isOwnerView,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(
            'Informations personnelles',
            [
              _buildInfoRow(
                  'Email', employee['email'] ?? 'Non renseigné', 'email'),
              _buildInfoRow(
                  'Téléphone', employee['phone'] ?? 'Non renseigné', 'phone'),
              _buildInfoRow('Adresse', employee['address'] ?? 'Non renseignée',
                  'location_on'),
              _buildInfoRow('Date de naissance',
                  employee['birthDate'] ?? 'Non renseignée', 'cake'),
            ],
          ),
          SizedBox(height: 3.h),
          if (isOwnerView) ...[
            _buildInfoCard(
              'Informations salariales',
              [
                _buildInfoRow('Taux horaire',
                    '${employee['hourlyRate'] ?? 0}€/h', 'euro'),
                _buildInfoRow('Type de contrat',
                    employee['contractType'] ?? 'CDI', 'description'),
                _buildInfoRow('Département',
                    employee['department'] ?? 'Service', 'business'),
              ],
            ),
            SizedBox(height: 3.h),
          ],
          _buildInfoCard(
            'Contact d\'urgence',
            [
              _buildInfoRow(
                  'Nom',
                  employee['emergencyContactName'] ?? 'Non renseigné',
                  'person'),
              _buildInfoRow(
                  'Téléphone',
                  employee['emergencyContactPhone'] ?? 'Non renseigné',
                  'phone'),
              _buildInfoRow(
                  'Relation',
                  employee['emergencyContactRelation'] ?? 'Non renseignée',
                  'family_restroom'),
            ],
          ),
          SizedBox(height: 3.h),
          _buildInfoCard(
            'Informations complémentaires',
            [
              _buildInfoRow('Numéro de sécurité sociale',
                  employee['socialSecurityNumber'] ?? 'Non renseigné', 'badge'),
              _buildInfoRow('Nationalité',
                  employee['nationality'] ?? 'Française', 'flag'),
              _buildInfoRow('Situation familiale',
                  employee['maritalStatus'] ?? 'Non renseignée', 'favorite'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 3.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, String iconName) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: iconName,
                color: AppTheme.lightTheme.primaryColor,
                size: 5.w,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  value,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
