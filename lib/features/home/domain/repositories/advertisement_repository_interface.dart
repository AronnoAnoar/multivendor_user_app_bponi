import 'package:foodeshibd_multivendor/common/enums/data_source_enum.dart';
import 'package:foodeshibd_multivendor/features/home/domain/models/advertisement_model.dart';
import 'package:foodeshibd_multivendor/interface/repository_interface.dart';

abstract class AdvertisementRepositoryInterface extends RepositoryInterface{
  @override
  Future<List<AdvertisementModel>?> getList({int? offset, DataSourceEnum? source});
}