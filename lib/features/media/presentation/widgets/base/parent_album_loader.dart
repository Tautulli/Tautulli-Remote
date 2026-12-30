import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/helpers/failure_helper.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/media_model.dart';
import '../../bloc/metadata_bloc.dart';

/// Loads an album's details when built. A tap before they have loaded waits for them, then opens the album.
class ParentAlbumLoader extends StatefulWidget {
  final ServerModel server;
  final int ratingKey;
  final void Function(MediaModel album) onOpen;
  final Widget Function(bool waiting, VoidCallback onTap) builder;

  const ParentAlbumLoader({
    super.key,
    required this.server,
    required this.ratingKey,
    required this.onOpen,
    required this.builder,
  });

  @override
  State<ParentAlbumLoader> createState() => _ParentAlbumLoaderState();
}

class _ParentAlbumLoaderState extends State<ParentAlbumLoader> {
  late final MetadataBloc _bloc;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _bloc = di.sl<MetadataBloc>(param1: context.read<SettingsBloc>())
      ..add(MetadataFetched(server: widget.server, ratingKey: widget.ratingKey));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _open(MediaModel album) => widget.onOpen(album.copyWith(mediaType: MediaType.photoAlbum));

  void _onTap() {
    final state = _bloc.state;
    if (state.status == BlocStatus.success) return _open(state.metadata!);
    if (state.status == BlocStatus.failure) {
      _bloc.add(MetadataFetched(server: widget.server, ratingKey: widget.ratingKey, freshFetch: true));
    }
    setState(() => _waiting = true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MetadataBloc, MetadataState>(
      bloc: _bloc,
      listener: (context, state) {
        if (!_waiting) return;
        if (state.status == BlocStatus.success) _open(state.metadata!);
        if (state.status == BlocStatus.failure) {
          setState(() => _waiting = false);
          Fluttertoast.showToast(
            toastLength: Toast.LENGTH_LONG,
            msg: FailureHelper.mapFailureToMessage(state.failure ?? GenericFailure()),
          );
        }
      },
      child: widget.builder(_waiting, _onTap),
    );
  }
}
