import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';

String contentTypeLabel(AppLocalizations l10n, ContentType t) => switch (t) {
  ContentType.article => l10n.typeArticle,
  ContentType.person => l10n.typePerson,
  ContentType.place => l10n.typePlace,
  ContentType.event => l10n.typeEvent,
  ContentType.concept => l10n.typeConcept,
  ContentType.organization => l10n.typeOrganization,
  ContentType.species => l10n.typeSpecies,
};
