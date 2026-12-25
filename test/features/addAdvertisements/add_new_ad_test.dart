import 'dart:async';
import 'dart:io';

import 'package:by3ly/core/app_services/local_services/ads_changes.dart';
import 'package:by3ly/core/app_services/remote_services/api_service.dart';
import 'package:by3ly/core/app_services/remote_services/end_points.dart';
import 'package:by3ly/core/errors/failure.dart';
import 'package:by3ly/core/general_models/general_model.dart';
import 'package:by3ly/features/addAdvertisements/data/models/ad_publishing_settings_model.dart';
import 'package:by3ly/features/addAdvertisements/data/models/ad_request.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/add_advertisements_repos_imple.dart';
import 'package:by3ly/features/addAdvertisements/data/repos/ad_image_downloader.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/ad_form_step.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_cubit.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/add_new_ad_states.dart';
import 'package:by3ly/features/addAdvertisements/presentation/view_model/republish_ad_cubit.dart';
import 'package:by3ly/features/advertisements/data/models/my_ads_data_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAddAdvertisementsRepos implements AddAdvertisementsRepos {
  Either<Failure, GeneralModel> result = right(
    GeneralModel(status: true, message: 'published'),
  );
  Either<Failure, AdPublishingSettingsModel> settings = right(
    const AdPublishingSettingsModel(price: 10),
  );

  /// Completes the pending request when set; otherwise answers at once.
  Completer<void>? gate;

  final addCalls = <(AdRequest, AdPayment?)>[];
  final editCalls = <(int, AdRequest)>[];
  final republishCalls = <(int, AdPayment?)>[];

  @override
  Future<Either<Failure, GeneralModel>> republishAd(
    int adId, {
    AdPayment? payment,
  }) async {
    republishCalls.add((adId, payment));
    await gate?.future;
    return result;
  }

  @override
  Future<Either<Failure, GeneralModel>> addNewAd(
    AdRequest request, {
    AdPayment? payment,
  }) async {
    addCalls.add((request, payment));
    await gate?.future;
    return result;
  }

  @override
  Future<Either<Failure, GeneralModel>> editAd(
    int adId,
    AdRequest request,
  ) async {
    editCalls.add((adId, request));
    await gate?.future;
    return result;
  }

  @override
  Future<Either<Failure, AdPublishingSettingsModel>>
  getAdPublishingSettings() async => settings;
}

/// Records the posted form instead of calling the server.
class FakeApiService implements ApiService {
  String? endPoint;
  FormData? form;

  @override
  Future<Response> postData({
    required String endPoint,
    dynamic data,
    Map<String, dynamic>? query,
    bool isMultipart = false,
    Map<String, String>? headers,
  }) async {
    this.endPoint = endPoint;
    form = data as FormData;
    return Response(
      requestOptions: RequestOptions(path: endPoint),
      data: {'status': true, 'message': 'published'},
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void fillValidForm(AddNewAdCubit cubit) {
  cubit
    ..selectCategory(1)
    ..selectSubCategory(2)
    ..selectCity(3)
    ..selectCenter(4);
  cubit.nameCon.text = ' iPhone ';
  cubit.descCon.text = 'Like new';
  cubit.priceCon.text = '1000';
  cubit.existingImages = ['https://x/1.png'];
}

void main() {
  late FakeAddAdvertisementsRepos repo;
  late AddNewAdCubit cubit;

  setUp(() {
    repo = FakeAddAdvertisementsRepos();
    cubit = AddNewAdCubit(repo);
  });

  tearDown(() => cubit.close());

  group('validation', () {
    test('each step reports what is missing', () {
      expect(
        cubit.validateStep(AdFormStep.category),
        AdFormError.categoryRequired,
      );
      cubit.selectCategory(1);
      expect(
        cubit.validateStep(AdFormStep.category),
        AdFormError.subCategoryRequired,
      );
      expect(cubit.validateStep(AdFormStep.details), AdFormError.nameRequired);
      expect(cubit.validateStep(AdFormStep.price), AdFormError.priceRequired);
      cubit.priceCon.text = '0';
      expect(cubit.validateStep(AdFormStep.price), AdFormError.priceRequired);
      expect(cubit.validateStep(AdFormStep.images), AdFormError.imagesRequired);
      expect(cubit.validateStep(AdFormStep.shipping), isNull);
      expect(cubit.validateStep(AdFormStep.location), AdFormError.cityRequired);
    });

    test('validate returns the first error in step order', () {
      expect(cubit.validate(), AdFormError.categoryRequired);
      fillValidForm(cubit);
      expect(cubit.validate(), isNull);
      cubit.selectCity(9); // resets the center
      expect(cubit.validate(), AdFormError.centerRequired);
    });

    test('changing the category resets the sub-category', () {
      cubit
        ..selectCategory(1)
        ..selectSubCategory(2)
        ..selectCategory(5);
      expect(cubit.subCategoryId, isNull);
    });

    test('discount percentage', () {
      cubit.priceCon.text = '200';
      cubit.discountCon.text = '50';
      expect(cubit.discountPercentage, 25);
      cubit.priceCon.text = '';
      expect(cubit.discountPercentage, isNull);
    });
  });

  group('submit', () {
    test('an incomplete form sends nothing', () async {
      await cubit.submit();
      expect(repo.addCalls, isEmpty);
      expect(cubit.state, isA<AddNewAdInitialState>());
    });

    test('publishes the trimmed fields and notifies AdsChanges', () async {
      fillValidForm(cubit);
      cubit.toggleUrgent(true);
      var notified = 0;
      final sub = AdsChanges.stream.listen((_) => notified++);

      await cubit.submit();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(cubit.state, isA<AddNewAdSuccessState>());
      expect((cubit.state as AddNewAdSuccessState).message, 'published');
      expect(notified, 1);
      final (request, payment) = repo.addCalls.single;
      expect(payment, isNull);
      expect(request.toFields(), {
        'name': 'iPhone',
        'description': 'Like new',
        'price': '1000',
        'is_negotiable': 0,
        'is_urgent': 1,
        'listing_type': 'sale',
        'category_id': 1,
        'sub_category_id': 2,
        'shipping_type': 'free',
        'condition': 'new',
        'city_id': 3,
        'center_id': 4,
      });
    });

    test('the discount amount is posted to addNewAds', () async {
      final api = FakeApiService();
      final cubit = AddNewAdCubit(AddAdvertisementsRepoImpl(api));
      addTearDown(cubit.close);
      fillValidForm(cubit);
      cubit.discountCon.text = ' 200 ';

      await cubit.submit();

      expect(cubit.state, isA<AddNewAdSuccessState>());
      expect(api.endPoint, EndPoints.addNewAds);
      final fields = Map.fromEntries(api.form!.fields);
      expect(fields['price'], '1000');
      expect(fields['discount'], '200');
    });

    test('a second submit while one is running is ignored', () async {
      fillValidForm(cubit);
      repo.gate = Completer<void>();
      final first = cubit.submit();
      expect(cubit.isSubmitting, isTrue);
      await cubit.submit();
      repo.gate!.complete();
      await first;
      expect(repo.addCalls, hasLength(1));
    });

    test('passes the payment along', () async {
      fillValidForm(cubit);
      await cubit.submit(payment: const AdPayment.wallet());
      expect(repo.addCalls.single.$2!.toFields(), {'payment_method': 'wallet'});
    });

    test('payment field errors ask for the payment step', () async {
      fillValidForm(cubit);
      repo.result = left(
        ServerFailure('pay first', fieldErrors: {'payment_method': 'x'}),
      );
      await cubit.submit();
      expect(cubit.state, isA<AddNewAdPaymentRequiredState>());
    });

    test('other failures and status false are errors', () async {
      fillValidForm(cubit);
      repo.result = left(ServerFailure('offline'));
      await cubit.submit();
      expect((cubit.state as AddNewAdErrorState).message, 'offline');

      repo.result = right(GeneralModel(status: false, message: 'rejected'));
      await cubit.submit();
      expect((cubit.state as AddNewAdErrorState).message, 'rejected');
    });
  });

  group('edit', () {
    final ad = Ads(
      id: 42,
      name: 'Old name',
      desc: '  ',
      description: 'From description',
      price: '500',
      discount: 50,
      isNegotiable: true,
      isUrgent: false,
      categoryId: 1,
      subCategoryId: 2,
      shippingType: 'paid',
      condition: 'bogus',
      cityId: '7',
      images: [
        Images(image: ' https://x/a.png '),
        Images(image: ''),
      ],
    );

    test('fillFromAd fills the form, falling back to the profile', () {
      cubit.fillFromAd(ad, profileCityId: 1, profileCenterId: 8);
      expect(cubit.isEditMode, isTrue);
      expect(cubit.nameCon.text, 'Old name');
      expect(cubit.descCon.text, 'From description');
      expect(cubit.discountCon.text, '50');
      expect(cubit.isNegotiable, isTrue);
      expect(cubit.shippingType, 'paid');
      expect(cubit.condition, 'new');
      expect(cubit.cityId, 7);
      expect(cubit.centerId, 8);
      expect(cubit.existingImages, ['https://x/a.png']);
    });

    test('submitEdit sends the ad id and only new images', () async {
      cubit.fillFromAd(ad, profileCenterId: 8);
      await cubit.submitEdit();
      final (adId, request) = repo.editCalls.single;
      expect(adId, 42);
      expect(request.images, isEmpty);
      expect(request.toFields()['discount'], '50');
      expect(cubit.state, isA<AddNewAdSuccessState>());
    });

    group('images', () {
      late FakeApiService api;
      late AddNewAdCubit cubit;
      late List<String> downloaded;
      var failDownloads = false;

      // Newest first, like the server lists them.
      final ad = Ads(
        id: 42,
        name: 'Ad',
        description: 'Text',
        price: '500',
        categoryId: 1,
        subCategoryId: 2,
        cityId: 7,
        centerId: 8,
        images: [
          Images(id: 3, image: 'https://x/3'),
          Images(id: 2, image: 'https://x/2'),
          Images(id: 1, image: 'https://x/1'),
        ],
      );

      setUp(() {
        api = FakeApiService();
        downloaded = [];
        failDownloads = false;
        cubit = AddNewAdCubit(
          AddAdvertisementsRepoImpl(
            api,
            downloadImage: (url) async {
              if (failDownloads) throw const SocketException('offline');
              downloaded.add(url);
              return MultipartFile.fromBytes([1], filename: url);
            },
          ),
        )..fillFromAd(ad);
        addTearDown(cubit.close);
      });

      List<String?> uploaded() => [
        for (final file in api.form!.files)
          if (file.key == 'images[]') file.value.filename,
      ];

      test('unchanged images are not uploaded', () async {
        await cubit.submitEdit();
        expect(cubit.state, isA<AddNewAdSuccessState>());
        expect(downloaded, isEmpty);
        expect(uploaded(), isEmpty);
      });

      test('adding one uploads the old ones, oldest first, then it', () async {
        final dir = Directory.systemTemp.createTempSync('ad_images');
        addTearDown(() => dir.deleteSync(recursive: true));
        cubit.images = [
          File('${dir.path}/new.jpg')..writeAsBytesSync([1]),
        ];
        await cubit.submitEdit();
        expect(api.endPoint, EndPoints.editAd);
        expect(uploaded(), [
          'https://x/1',
          'https://x/2',
          'https://x/3',
          'new.jpg',
        ]);
      });

      test('removing one uploads only the remaining ones', () async {
        cubit.removeExistingImage(1);
        await cubit.submitEdit();
        expect(uploaded(), ['https://x/1', 'https://x/3']);
      });

      test('nothing is saved when an old image cannot be loaded', () async {
        failDownloads = true;
        cubit.removeExistingImage(0);
        await cubit.submitEdit();
        expect(cubit.state, isA<AddNewAdErrorState>());
        expect(api.form, isNull);
      });
    });

    test('removing images', () {
      cubit.fillFromAd(ad);
      cubit.images = [File('a.jpg'), File('b.jpg')];
      cubit.removeImage(0);
      cubit.removeExistingImage(0);
      cubit.removeImage(5);
      expect(cubit.images.single.path, 'b.jpg');
      expect(cubit.existingImages, isEmpty);
      expect(cubit.totalImagesCount, 1);
    });
  });

  group('downloadAdImage', () {
    late HttpServer server;
    late String contentType;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        request.response.headers.set('content-type', contentType);
        request.response.add([1, 2, 3]);
        request.response.close();
      });
    });
    tearDown(() => server.close(force: true));

    test('names the file after its type', () async {
      contentType = 'image/jpeg';
      final file = await downloadAdImage(
        'http://127.0.0.1:${server.port}/product-images/317',
      );
      expect(file.filename, '317.jpg');
      expect(file.contentType.toString(), 'image/jpeg');
      expect(file.length, 3);
    });

    test('rejects a page that is not an image', () {
      contentType = 'text/html; charset=utf-8';
      expect(
        downloadAdImage('http://127.0.0.1:${server.port}/product-images/317'),
        throwsFormatException,
      );
    });
  });

  group('AdPayment', () {
    test('transfer sends its method and trimmed reference', () {
      const payment = AdPayment.transfer(
        method: 'vodafone_cash',
        receiptPath: '/tmp/r.png',
        transferReference: ' 123 ',
      );
      expect(payment.toFields(), {
        'payment_method': 'vodafone_cash',
        'transfer_reference': '123',
      });
    });
  });

  group('AdPublishingSettingsModel', () {
    test('parses the envelope and labels the price', () {
      final model = AdPublishingSettingsModel.fromJson({
        'data': {
          'price': '10.0',
          'currency': 'EGP',
          'payment_methods': [
            {'code': 'instapay', 'account': '0100'},
          ],
        },
      });
      expect(model.price, 10);
      expect(model.priceLabel, '10 ج.م');
      expect(model.isFree, isFalse);
      expect(model.paymentMethods.single.code, 'instapay');
    });

    test('a missing price is free', () {
      final model = AdPublishingSettingsModel.fromJson({'currency': 'USD'});
      expect(model.isFree, isTrue);
      expect(model.priceLabel, isNull);
      expect(model.currencyLabel, 'USD');
      expect(formatAmount(12.5), '12.5');
    });
  });

  group('RepublishAdCubit', () {
    late RepublishAdCubit republish;

    setUp(() => republish = RepublishAdCubit(repo, adId: 15));
    tearDown(() => republish.close());

    test('sends the ad id and the payment without the ad form', () async {
      await republish.submit(payment: const AdPayment.wallet());
      final (adId, payment) = repo.republishCalls.single;
      expect(adId, 15);
      expect(payment?.method, AdPayment.walletMethod);
      expect(repo.addCalls, isEmpty);
      expect(republish.state, isA<AddNewAdSuccessState>());
    });

    test('missing payment fields ask for payment', () async {
      repo.result = left(
        ServerFailure(
          'pay',
          fieldErrors: {
            'payment_method': ['required'],
          },
        ),
      );
      await republish.submit();
      expect(republish.state, isA<AddNewAdPaymentRequiredState>());
    });

    test('a second tap while sending is ignored', () async {
      repo.gate = Completer<void>();
      final first = republish.submit();
      await republish.submit();
      repo.gate!.complete();
      await first;
      expect(repo.republishCalls, hasLength(1));
    });
  });
}
