import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/state/state.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/loading_widget.dart';
import '../../../../../core/widgets/mazaji_robot/floating_split_bottom_bar.dart';
import '../../../../../core/widgets/shimmer_widget.dart';
import '../../../../offers/presentation/page/best_offers_in_home_page.dart';
import '../../../property_details/data/models/features_model.dart';
import '../../../search_and_filter/presentation/riverpod/search_and_filter_riverpod.dart';
import '../riverpod/home_riverpod.dart';
import '../widgets/shimmer_home_widget.dart';
import '../widgets/sliver_app_bar_home_widget.dart';
import '../../../cities/presentation/widget/discover_destinations_widget.dart';
import '../widgets/offers_widget.dart';
import '../widgets/property_list_widget.dart';
import '../widgets/property_view_type_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final initialOffset = ref.read(scrollOffsetProvider);
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    var numberFilter = ref.watch(getFilterTypeProvider);
    var idsFeatures = ref.watch(getFeaturesProvider);
    ref.read(scrollOffsetProvider.notifier).state = _scrollController.offset;
    // ============ Pagination ============
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final state = ref.read(getAllPropertyProvider(
          Tuple2(numberFilter ?? 'most_booked', idsFeatures ?? '')));
      if (state.stateData != States.loadingMore) {
        ref
            .read(getAllPropertyProvider(
                    Tuple2(numberFilter ?? 'most_booked', idsFeatures ?? ''))
                .notifier)
            .getData(moreData: true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var numberFilter = ref.watch(getFilterTypeProvider);
    var idsFeatures = ref.watch(getFeaturesProvider);
    var state =
        ref.watch(getAllPropertyProvider(const Tuple2('most_booked', '')));

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primaryColor,
        backgroundColor: Colors.white,
        displacement: 40,
        strokeWidth: 2.5,
        onRefresh: () async {
          ref.invalidate(getAllPropertyProvider);
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              floating: false,
              delegate: SliverAppBarHomeWidget(),
            ),
            SliverToBoxAdapter(
              child: CheckStateInGetApiDataWidget(
                state: state,
                refresh: () {
                  ref.invalidate(getAllPropertyProvider);
                },
                widgetOfLoading: const ShimmerHomeWidget(),
                widgetOfData: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.data.banners.isNotEmpty) ...[
                      4.5.h.verticalSpace,
                      OffersWidget(
                        banners: state.data.banners,
                      ),
                      4.5.h.verticalSpace,
                    ],
                    DiscoverDestinationsWidget(
                      cities: state.data.cities,
                    ),
                    const BestOffers(),
                    6.h.verticalSpace,
                    PropertyViewTypeWidget(
                      features: state.data.features,
                    ),
                  ],
                ),
              ),
            ),
            if (state.stateData == States.error)
              const SliverToBoxAdapter(child: SizedBox.shrink())
            else
              Consumer(
                builder: (context, ref, child) {
                  if (numberFilter != null || idsFeatures != null) {
                    state = ref.watch(getAllPropertyProvider(Tuple2(
                        numberFilter ?? 'most_booked', idsFeatures ?? '')));
                  }

                  return PropertySliverListWidget(
                    properties: state.data.property.data,
                    isLoading: state.stateData == States.loading,
                  );
                },
              ),
            if (state.stateData == States.loadingMore)
              const SliverToBoxAdapter(
                  child: CircularProgressIndicatorWidget()),
            SliverToBoxAdapter(
              child: SizedBox(
                height: FloatingSplitBottomBar.resolveContentBottomClearance(
                  context,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
