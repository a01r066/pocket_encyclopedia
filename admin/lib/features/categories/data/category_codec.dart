import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../domain/category_draft.dart';

abstract final class CategoryCodec {
  static const _known = {
    'title', 'description', 'icon', 'accent', 'order', 'parentId', 'packageId', 'updatedAt', 'updatedBy', 'i18n',
  };

  static CategoryDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    return CategoryDraft(
      id: id,
      title: textAt(data, vi, 'title'),
      description: textAt(data, vi, 'description'),
      icon: categoryIcons.contains(data['icon']) ? data['icon'] as String : 'other',
      accent: str(data['accent']).isEmpty ? '#3D6B7D' : str(data['accent']),
      order: intOr(data['order'], 0),
      parentId: str(data['parentId']).isEmpty ? null : str(data['parentId']),
      packageId: str(data['packageId']).isEmpty ? null : str(data['packageId']),
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  static Map<String, dynamic> toDoc(CategoryDraft c) => {
        ...c.passthrough,
        'title': c.title.enValue,
        'description': c.description.enValue,
        'icon': c.icon,
        'accent': c.accent.toUpperCase(),
        'order': c.order,
        'parentId': ?c.parentId,
        'packageId': ?c.packageId,
        'updatedAt': c.updatedAt,
        'updatedBy': c.updatedBy,
        'i18n': ?i18nField({'title': c.title.vi, 'description': c.description.vi}, c.otherI18n),
      };
}
