import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';

class AgentDetailsPage extends StatefulWidget {
  final Agent agent;
  const AgentDetailsPage({super.key, required this.agent});

  @override
  State<AgentDetailsPage> createState() => _AgentDetailsPageState();
}

class _AgentDetailsPageState extends State<AgentDetailsPage> {
  int selectedAbilityIndex = 0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // گرفتن رنگ‌های پس‌زمینه ایجنت (اگر خالی بود، یه پیش‌فرض می‌ذاریم)
    final colors = widget.agent.backgroundColors.isNotEmpty
        ? widget.agent.backgroundColors.map((c) => HexColor(c)).toList()
        : [Colors.redAccent, const Color(0xFF0F1923)];

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors.length >= 2
                ? [colors[0], colors[1]]
                : [Colors.redAccent, const Color(0xFF0F1923)],
          ),
        ),
        child: Stack(
          children: [
            // ۱. لایه اول: عکس پس‌زمینه (الگو)
            if (widget.agent.backgroundImage.isNotEmpty)
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: widget.agent.backgroundImage,
                  fit: BoxFit.cover,
                  // ✅ پس‌زمینه رو تیره‌تر کردیم تا حواس کاربر به ایجنت باشه
                  color: Colors.black.withValues(alpha: 0.6),
                  colorBlendMode: BlendMode.darken,
                  errorWidget: (c, u, e) => const SizedBox(),
                ),
              ),

            // ۲. لایه دوم: گرادیانت رنگی
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors.length >= 2
                        ? [
                            colors[0].withValues(alpha: 0.7),
                            colors[1].withValues(alpha: 0.9),
                          ]
                        : [
                            Colors.redAccent.withValues(alpha: 0.7),
                            const Color(0xFF0F1923),
                          ],
                  ),
                ),
              ),
            ),

            // ۳. لایه سوم: عکس خود ایجنت
            Positioned(
              top: 80, // فاصله از بالا (همون‌طور که بود)
              left: 0,
              right: 0,
              child: Transform.scale(
                // ✅ این عدد رو کم و زیاد کن تا اندازه عکس تنظیم بشه (مثلاً 1.2 یا 1.5)
                scale: 1.5,
                child: CachedNetworkImage(
                  imageUrl: widget.agent.fullPortrait,
                  height: 500, // ارتفاع پایه رو دست نزن
                  fit: BoxFit.contain,
                  errorWidget: (c, u, e) => const Icon(Icons.error, size: 100),
                ),
              ),
            ),
            // دکمه بازگشت و نام ایجنت
            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Column(
                    children: [
                      Text(
                        widget.agent.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        widget.agent.role.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  // دکمه ستاره (علاقه‌مندی‌ها)
                  BlocBuilder<AgentsBloc, AgentsState>(
                    builder: (context, state) {
                      bool isFavorite = false;
                      if (state is AgentsSuccess) {
                        isFavorite = state.favoriteIds.contains(
                          widget.agent.id,
                        );
                      }
                      return IconButton(
                        icon: Icon(
                          isFavorite ? Icons.star : Icons.star_border,
                          color: isFavorite ? Colors.yellow : Colors.white,
                          size: 30,
                        ),
                        onPressed: () {
                          context.read<AgentsBloc>().add(
                            ToggleFavoriteEvent(widget.agent.id, !isFavorite),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            // بخش پایین: توضیحات و توانایی‌ها
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                // ✅ ارتفاع کادر رو کمتر کردیم تا کل کادر بیاد بالاتر
                height: 220,
                // ✅ پدینگ بالا رو کمتر کردیم تا آیکون‌ها بالاتر قرار بگیرن
                padding: const EdgeInsets.only(
                  top: 16,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    // ✅ آیکون‌ها حالا در یک Row وسط‌چین قرار گرفتن
                    SizedBox(
                      height: 60,
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center, // وسط چین کردن
                        children: widget.agent.abilities.map((ability) {
                          final index = widget.agent.abilities.indexOf(ability);
                          final isSelected = selectedAbilityIndex == index;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedAbilityIndex = index;
                              });
                            },
                            child: Container(
                              // فاصله بین آیکون‌ها رو تنظیم کردیم
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: ability.iconUrl,
                                width: 35, // سایز آیکون‌ها
                                color: isSelected ? Colors.black : Colors.white,
                                errorWidget: (c, u, e) =>
                                    const Icon(Icons.star, color: Colors.white),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // ✅ فاصله بین آیکون‌ها و متن رو خیلی کم کردیم
                    const SizedBox(height: 12),

                    // متن توضیحات
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          widget.agent.abilities.isNotEmpty
                              ? widget
                                    .agent
                                    .abilities[selectedAbilityIndex]
                                    .description
                              : widget.agent.description,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
