import '../../../quotes/domain/entities/quote_entity.dart';
import '../../../schedule/domain/entities/job_entity.dart';
import '../entities/client_entity.dart';
import '../entities/client_summary_entity.dart';

/// Abstract contract for reading, validating, and persisting CRM clients.
abstract interface class ClientsRepository {
  Future<List<ClientSummaryEntity>> fetchClientSummaries();
  Future<ClientEntity> fetchClientById(String clientId);
  Future<ClientEntity> saveClient(ClientEntity client);
  Future<({List<QuoteEntity> quotes, List<JobEntity> jobs})> fetchClientHistory(
    String clientId,
  );
  Stream<void> watchChanges();
}
