part of 'figure_study.dart';

const _studies = <String, List<ApexStudyStep>>{
  'i1BsoeK9vUCWCz': [
    ApexStudyStep(
      Rect.fromLTRB(.13, .15, .61, .78),
      "Нагрузка прижимает шину к дороге.",
      "Load presses the tyre against the road.",
      path: [Offset(0.34, 0.65), Offset(0.34, 0.79)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.19, .62, .59, .89),
      "Сила трения действует вдоль покрытия, против относительного скольжения.",
      "Friction acts along the road, opposing relative slip.",
      path: [Offset(0.27, 0.74), Offset(0.49, 0.74)],
    ),
  ],
  'i1cNawPMgRwrucc': [
    ApexStudyStep(
      Rect.fromLTRB(.14, .13, .88, .53),
      "На горизонтальной дороге вектор силы направлен вдоль движения тележки.",
      "On level ground, the force vector points along the cart’s motion.",
      path: [Offset(0.56, 0.35), Offset(0.82, 0.35)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.14, .52, .88, .89),
      "На уклоне сравните направление силы с наклонной траекторией тележки.",
      "On a slope, compare the force direction with the cart’s inclined path.",
      path: [Offset(0.69, 0.7), Offset(0.83, 0.8)],
    ),
  ],
  'i18S9ABoGYglmz': [
    ApexStudyStep(
      Rect.fromLTRB(.18, .12, .73, .74),
      "Боковые силы приложены в пятнах контакта четырёх шин.",
      "Lateral forces act at the four tyre contact patches.",
      path: [Offset(0.33, 0.35), Offset(0.39, 0.46)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.34, .21, .91, .84),
      "Их моменты относительно центра масс зависят от плеча и направления силы.",
      "Their moments about the centre of mass depend on lever arm and force direction.",
      path: [Offset(0.52, 0.48), Offset(0.68, 0.41)],
    ),
  ],
  'i1eHrk2MZMRpFz': [
    ApexStudyStep(
      Rect.fromLTRB(.16, .09, .49, .97),
      "Приложите боковую силу в точке, указанной стрелкой.",
      "Apply the lateral force at the arrow’s point of application.",
      path: [Offset(0.39, 0.75), Offset(0.48, 0.75)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.52, .08, .88, .97),
      "Сравните плечо силы: одно и то же усилие может создавать разный момент.",
      "Compare lever arms: the same force can produce different moments.",
      path: [Offset(0.65, 0.75), Offset(0.83, 0.75)],
    ),
  ],
  'i15H6tpyCeFoC': [
    ApexStudyStep(
      Rect.fromLTRB(.56, .05, .95, .92),
      "Пружина сжимается при ходе колеса и запасает энергию.",
      "Wheel travel compresses the spring and stores energy.",
      path: [Offset(0.79, 0.23), Offset(0.77, 0.43)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.54, .27, .94, .97),
      "При обратном ходе пружина отдаёт энергию, а амортизатор гасит колебания.",
      "On rebound the spring releases energy while the damper limits oscillation.",
      path: [Offset(0.77, 0.43), Offset(0.79, 0.23)],
    ),
  ],
  'i1kqNsP2CP9ptG': [
    ApexStudyStep(
      Rect.fromLTRB(.16, .15, .58, .89),
      "Коленвал передаёт вращение через привод ГРМ.",
      "The crankshaft transmits rotation through the timing drive.",
      path: [Offset(0.39, 0.73), Offset(0.35, 0.53), Offset(0.41, 0.32)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.30, .12, .79, .68),
      "Метки показывают путь передачи вращения к распредвалу.",
      "The markers follow the drive to the camshaft.",
      path: [Offset(0.41, 0.32), Offset(0.51, 0.39), Offset(0.52, 0.58)],
    ),
  ],
  'i1aFzk2zCmO3Fz': [
    ApexStudyStep(
      Rect.fromLTRB(.09, .03, .94, .37),
      "При большом демпфировании отклик возвращается к равновесию без повторяющихся колебаний.",
      "With heavy damping the response returns to equilibrium without sustained oscillation.",
      sweep: Axis.horizontal,
      sweepBounds: (.182, .634),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.09, .35, .94, .65),
      "При критическом демпфировании отклик гаснет без повторяющихся переходов через равновесие.",
      "With critical damping the response dies out without repeatedly crossing equilibrium.",
      sweep: Axis.horizontal,
      sweepBounds: (.182, .634),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.09, .64, .94, .96),
      "При малом демпфировании колебания проходят через равновесие и затухают.",
      "With light damping, oscillations cross equilibrium and decay.",
      sweep: Axis.horizontal,
      sweepBounds: (.182, .634),
    ),
  ],
  'i1ZXUwqf4A9N2EE': [
    ApexStudyStep(
      Rect.fromLTRB(.10, .28, .51, .93),
      "Переднее колесо и кузов реагируют на неровность.",
      "The front wheel and body respond to the bump.",
      oscillates: true,
      path: [Offset(0.24, 0.66), Offset(0.24, 0.86)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.46, .28, .92, .93),
      "Задняя ось проходит неровность позже. Сравните фазы откликов.",
      "The rear axle reaches the bump later. Compare the response phases.",
      oscillates: true,
      path: [Offset(0.76, 0.86), Offset(0.76, 0.66)],
    ),
  ],
  'i1dTWg1IZGMxo7c': [
    ApexStudyStep(
      Rect.fromLTRB(.07, .03, .95, .37),
      "Сравните положение пиков верхней пары кривых по горизонтали.",
      "Compare the horizontal positions of the peaks in the top pair.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .73),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.07, .35, .95, .67),
      "Одинаковая частота не требует совпадения пиков: сдвиг показывает разность фаз.",
      "Equal frequency does not require coincident peaks. The offset is the phase difference.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .73),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.07, .65, .95, .98),
      "Продолжайте с той же горизонтальной шкалой при сравнении другой пары.",
      "Use the same horizontal scale when comparing the other pair.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .73),
    ),
  ],
  'i1ZyPHy7clRGNz': [
    ApexStudyStep(
      Rect.fromLTRB(.14, .04, .93, .53),
      "Верхняя панель показывает амплитуду. Найдите максимум около резонанса.",
      "The upper panel shows amplitude. Find the peak near resonance.",
      sweep: Axis.horizontal,
      sweepBounds: (.15, .85),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.14, .51, .93, .98),
      "Нижняя панель показывает фазовый сдвиг для той же частоты возбуждения.",
      "The lower panel shows phase lag at the same excitation frequency.",
      sweep: Axis.horizontal,
      sweepBounds: (.15, .85),
    ),
  ],
  'i1M9CgFyD4wRdz': [
    ApexStudyStep(
      Rect.fromLTRB(.20, .18, .85, .62),
      "Груз движется вдоль пружины, меняя её длину.",
      "The mass moves along the spring and changes its length.",
      oscillates: true,
      path: [Offset(0.66, 0.51), Offset(0.79, 0.51)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.21, .47, .78, .86),
      "Амортизатор сопротивляется движению груза относительно опоры.",
      "The damper resists motion of the mass relative to the support.",
      oscillates: true,
      path: [Offset(0.35, 0.66), Offset(0.63, 0.66)],
    ),
  ],
  'i1gTC6u5EpTaTcc': [
    ApexStudyStep(
      Rect.fromLTRB(.24, .12, .79, .86),
      "Боковая сила действует на шину в поперечном направлении.",
      "The lateral force acts across the tyre.",
      path: [Offset(0.46, 0.22), Offset(0.67, 0.22)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.24, .49, .84, .93),
      "Сравните середину шины и смещённое пятно контакта.",
      "Compare the tyre centre with its displaced contact patch.",
      path: [Offset(0.5, 0.81), Offset(0.58, 0.81)],
    ),
  ],
  'i1jjk0BHFod14': [
    ApexStudyStep(
      Rect.fromLTRB(.28, .10, .75, .93),
      "Одна линия показывает фактическое направление движения колеса.",
      "One line shows the actual direction of wheel travel.",
      path: [Offset(0.45, 0.72), Offset(0.45, 0.25)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.28, .10, .79, .93),
      "Другая показывает плоскость вращения. Угол между направлениями — угол увода.",
      "The other shows the wheel plane. Their difference is the slip angle.",
      path: [Offset(0.45, 0.72), Offset(0.58, 0.22)],
    ),
  ],
  'i1rZtpsbh8Omub': [
    ApexStudyStep(
      Rect.fromLTRB(.39, .05, .72, .61),
      "Рыскание — поворот вокруг вертикальной оси.",
      "Yaw is rotation about the vertical axis.",
      path: [Offset(0.5, 0.34), Offset(0.55, 0.29), Offset(0.62, 0.32)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.16, .35, .55, .90),
      "Крен — поворот вокруг продольной оси автомобиля.",
      "Roll is rotation about the vehicle’s longitudinal axis.",
      path: [Offset(0.29, 0.64), Offset(0.35, 0.56), Offset(0.42, 0.67)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.57, .35, .90, .84),
      "Тангаж — поворот вокруг поперечной оси.",
      "Pitch is rotation about the lateral axis.",
      path: [Offset(0.74, 0.6), Offset(0.79, 0.52), Offset(0.81, 0.43)],
    ),
  ],
  'i1DNBLJSQTd7Z7E': [
    ApexStudyStep(
      Rect.fromLTRB(.17, .06, .96, .57),
      "Вверху показана ступень команды на руле. Сравните нарастание отклика.",
      "At the top is a steering step. Compare how the response builds.",
      sweep: Axis.horizontal,
      sweepBounds: (.25, .88),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.17, .53, .96, .97),
      "Кривые сравнивают разные реакции автомобиля во времени.",
      "The curves compare different vehicle responses over time.",
      sweep: Axis.horizontal,
      sweepBounds: (.25, .88),
    ),
  ],
  'i1INsZkAIbePluH': [
    ApexStudyStep(
      Rect.fromLTRB(.19, .06, .92, .51),
      "Верхняя панель сравнивает чувствительность к периодическому повороту руля.",
      "The upper panel compares sensitivity to periodic steering.",
      sweep: Axis.horizontal,
      sweepBounds: (.22, .82),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.19, .51, .92, .98),
      "Нижняя панель сравнивает фазовое запаздывание на той же частоте.",
      "The lower panel compares phase lag at the same frequency.",
      sweep: Axis.horizontal,
      sweepBounds: (.22, .82),
    ),
  ],
  'i1GA7ZDBLYe31': [
    ApexStudyStep(
      Rect.fromLTRB(.14, .09, .93, .51),
      "Амплитуда меняется с частотой. Указатель проходит через пик.",
      "Amplitude varies with frequency. The cursor passes through the peak.",
      sweep: Axis.horizontal,
      sweepBounds: (.16, .77),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.14, .52, .93, .96),
      "На отдельной шкале показана фаза, также в зависимости от частоты.",
      "Phase is shown on a separate scale against the same frequency.",
      sweep: Axis.horizontal,
      sweepBounds: (.16, .77),
    ),
  ],
  'i1x5CktEmdScxSH': [
    ApexStudyStep(
      Rect.fromLTRB(.30, .04, .89, .52),
      "Подрессоренная масса — кузов над пружинами.",
      "The sprung mass is the body above the springs.",
      path: [Offset(0.64, 0.35), Offset(0.64, 0.19)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.29, .45, .89, .96),
      "Колесо и другие неподрессоренные детали образуют второй уровень колебаний.",
      "The wheel and other unsprung components form the second oscillating level.",
      path: [Offset(0.64, 0.73), Offset(0.64, 0.55)],
    ),
  ],
  'i1ydPPTVH0TGLz': [
    ApexStudyStep(
      Rect.fromLTRB(.01, .04, .35, .62),
      "При синфазном ходе передняя и задняя части движутся вместе.",
      "During in-phase travel the front and rear move together.",
      oscillates: true,
      path: [Offset(0.17, 0.31), Offset(0.17, 0.14)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.33, .04, .68, .62),
      "При противофазном ходе подъём одной стороны совпадает с опусканием другой.",
      "During out-of-phase travel one end rises as the other falls.",
      oscillates: true,
      path: [Offset(0.48, 0.3), Offset(0.48, 0.13)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.66, .04, .99, .62),
      "Сравните смешанный режим с двумя крайними случаями.",
      "Compare the combined mode with both limiting cases.",
      oscillates: true,
      path: [Offset(0.8, 0.3), Offset(0.8, 0.14)],
    ),
  ],
  'i1LAqYIAwprN3RH': [
    ApexStudyStep(
      Rect.fromLTRB(.07, .03, .96, .37),
      "Каждая панель показывает свой отклик подвески на неровность.",
      "Each panel shows a different response to a road disturbance.",
      sweep: Axis.horizontal,
      sweepBounds: (.23, .77),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.07, .34, .96, .69),
      "Сравните высоту и время первого пика в другом варианте настройки.",
      "Compare the first peak height and timing with the other setup.",
      sweep: Axis.horizontal,
      sweepBounds: (.23, .77),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.07, .66, .96, .98),
      "Проследите, как меняется затухание после начального толчка.",
      "Observe how the response decays after the initial disturbance.",
      sweep: Axis.horizontal,
      sweepBounds: (.23, .77),
    ),
  ],
  'i1CHm6BiuQz47O': [
    ApexStudyStep(
      Rect.fromLTRB(.04, .04, .50, .52),
      "Верхняя кривая слева показывает изменение хода подвески.",
      "The upper left trace shows suspension travel changing over time.",
      sweep: Axis.horizontal,
      sweepBounds: (.13, .46),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .04, .98, .52),
      "Сравните продолжительность и размах колебаний в правом варианте.",
      "Compare the oscillation duration and amplitude in the right-hand case.",
      sweep: Axis.horizontal,
      sweepBounds: (.57, .91),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.04, .51, .50, .97),
      "Нижняя кривая показывает тангаж кузова, отдельно от хода подвески.",
      "The lower trace shows body pitch separately from suspension travel.",
      sweep: Axis.horizontal,
      sweepBounds: (.13, .46),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .51, .98, .97),
      "Сравните затухание тангажа в двух вариантах.",
      "Compare how quickly pitch decays in the two cases.",
      sweep: Axis.horizontal,
      sweepBounds: (.57, .91),
    ),
  ],
  'i1jSiRb8jXMEudB': [
    ApexStudyStep(
      Rect.fromLTRB(.04, .12, .49, .96),
      "Левая поверхность показывает зависимость резонансной частоты от настроек и поворачиваемости.",
      "The left surface relates resonance frequency to setup and steering behaviour.",
      path: [Offset(0.14, 0.77), Offset(0.27, 0.55), Offset(0.39, 0.36)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .12, .96, .96),
      "Правая поверхность показывает другую характеристику. Сравнивайте наклон каждой поверхности по её подписям.",
      "The right surface shows another response characteristic. Read its slope using its own axis labels.",
      path: [Offset(0.64, 0.34), Offset(0.78, 0.56), Offset(0.88, 0.76)],
    ),
  ],
  'i17VlJJ5RWrxLhH': [
    ApexStudyStep(
      Rect.fromLTRB(.17, .03, .76, .39),
      "Газы сначала занимают разные области.",
      "The gases initially occupy separate regions.",
    ),
    ApexStudyStep(
      Rect.fromLTRB(.18, .31, .78, .72),
      "После соединения частицы распространяются по общему объёму.",
      "After joining the volumes, particles spread through the combined space.",
    ),
    ApexStudyStep(
      Rect.fromLTRB(.18, .60, .78, .96),
      "Смешанное состояние вероятнее самопроизвольного разделения.",
      "A mixed state is more probable than spontaneous separation.",
    ),
  ],
  'i10gzcM34vf3I': [
    ApexStudyStep(
      Rect.fromLTRB(.11, .08, .89, .61),
      "Самопроизвольный перенос тепла идёт от горячего тела к холодному.",
      "Heat flows spontaneously from the warmer body to the colder body.",
      path: [Offset(0.38, 0.36), Offset(0.6, 0.36)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .40, .90, .93),
      "Перечёркнутая стрелка показывает обратный путь, которому нужна внешняя работа.",
      "The crossed arrow marks the reverse transfer, which requires external work.",
    ),
  ],
  'i1GiU9sJ5wxRe8E': [
    ApexStudyStep(
      Rect.fromLTRB(.11, .04, .94, .51),
      "Прямой обратимый цикл получает тепло и совершает работу.",
      "The forward reversible cycle receives heat and produces work.",
      path: [Offset(0.33, 0.27), Offset(0.53, 0.27), Offset(0.74, 0.27)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.11, .51, .94, .98),
      "В обратном цикле подводимая работа переносит тепло от холодного резервуара к горячему.",
      "In reverse, supplied work moves heat from the cold reservoir to the hot one.",
      path: [Offset(0.74, 0.74), Offset(0.53, 0.74), Offset(0.33, 0.74)],
    ),
  ],
  'i1isZb5TJ6fAqcc': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .04, .93, .51),
      "Реальный двигатель создаёт работу с потерями.",
      "A real engine produces work with losses.",
      path: [Offset(0.31, 0.28), Offset(0.51, 0.28), Offset(0.72, 0.28)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .51, .93, .98),
      "Обратный ход реального процесса нельзя получить простым обращением стрелок.",
      "Reversing the arrows does not reverse a real irreversible process.",
    ),
  ],
  'i1rI8mn34qkekuH': [
    ApexStudyStep(
      Rect.fromLTRB(.08, .12, .88, .82),
      "В широком сечении скорость потока ниже, чем в горловине.",
      "Flow speed is lower in the wide section than at the throat.",
      path: [Offset(0.35, 0.4), Offset(0.48, 0.4), Offset(0.63, 0.4)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.36, .15, .94, .80),
      "В сужении скорость растёт, статическое давление падает в принятой идеальной модели.",
      "In the constriction, speed rises and static pressure falls in the ideal model shown.",
      path: [Offset(0.54, 0.4), Offset(0.67, 0.4), Offset(0.84, 0.4)],
    ),
  ],
  'i1z8KZBsbgtRKuB': [
    ApexStudyStep(
      Rect.fromLTRB(.05, .03, .93, .32),
      "Вихревая нить показывает локальную структуру вращения в потоке.",
      "The vortex filament represents a local rotating flow structure.",
      path: [Offset(0.28, 0.17), Offset(0.49, 0.17), Offset(0.7, 0.17)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.08, .33, .91, .96),
      "На плоскости разрыва сопоставлены слои с разной касательной скоростью.",
      "The discontinuity surface separates layers with different tangential velocities.",
      path: [Offset(0.24, 0.61), Offset(0.46, 0.58), Offset(0.59, 0.55)],
    ),
  ],
  'i1Av3RglG9wvAG': [
    ApexStudyStep(
      Rect.fromLTRB(.08, .08, .88, .53),
      "Верхний слой идёт быстрее. Сравните длину стрелок.",
      "The upper layer moves faster. Compare the arrow lengths.",
      path: [Offset(0.29, 0.29), Offset(0.48, 0.29), Offset(0.75, 0.29)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.08, .43, .82, .88),
      "Нижний слой идёт медленнее. Разность скоростей создаёт сдвиг.",
      "The lower layer moves more slowly. The velocity difference creates shear.",
      path: [Offset(0.27, 0.6), Offset(0.38, 0.6), Offset(0.52, 0.6)],
    ),
  ],
  'i1KBV8jxTeSx18E': [
    ApexStudyStep(
      Rect.fromLTRB(.09, .11, .52, .83),
      "Поток подходит к поверхности и формирует замедленный слой.",
      "Flow approaches the surface and forms a slower layer.",
      path: [Offset(0.14, 0.37), Offset(0.3, 0.37)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.52, .10, .96, .86),
      "У стенки скорость стремится к нулю, дальше растёт к скорости внешнего потока.",
      "Velocity approaches zero at the wall and rises toward the outer flow speed.",
      path: [Offset(0.74, 0.5), Offset(0.74, 0.35)],
    ),
  ],
  'i1pWCkOcHpMGd': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .03, .93, .52),
      "Общий поток проходит над профилем. Кружок указывает увеличенный участок.",
      "Flow passes over the profile. The circle indicates the magnified area.",
      path: [Offset(0.24, 0.24), Offset(0.47, 0.21), Offset(0.76, 0.31)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.20, .48, .64, .94),
      "В увеличении показано, как скорость меняется от поверхности к внешнему потоку.",
      "The inset shows velocity changing from the surface to the outer flow.",
      path: [Offset(0.37, 0.71), Offset(0.45, 0.64)],
    ),
  ],
  'i13OyN0BgvmTycc': [
    ApexStudyStep(
      Rect.fromLTRB(.07, .12, .53, .94),
      "Непрерывная кривая представляет поле между точками.",
      "The continuous curve represents the field between sample locations.",
      sweep: Axis.horizontal,
      sweepBounds: (.15, .50),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.54, .12, .98, .94),
      "Дискретный расчёт знает значения только в узлах.",
      "A discrete calculation knows values only at its sample locations.",
      sweep: Axis.horizontal,
      sweepBounds: (.55, .89),
    ),
  ],
  'i1M5SSamWdm577E': [
    ApexStudyStep(
      Rect.fromLTRB(.03, .10, .50, .94),
      "Ломаная соединяет известные узлы прямыми отрезками.",
      "The polyline joins known samples with straight segments.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .45),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.49, .10, .98, .94),
      "Гладкая аппроксимация использует те же отсчёты, но даёт другую форму между ними.",
      "A smooth approximation uses the same samples but differs between them.",
      sweep: Axis.horizontal,
      sweepBounds: (.56, .91),
    ),
  ],
  'i14LjEgOgmeJHO': [
    ApexStudyStep(
      Rect.fromLTRB(.03, .05, .98, .49),
      "Сравните исходные значения и приближённое решение верхней пары.",
      "Compare the initial values and approximation in the upper pair.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .43),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.03, .51, .98, .97),
      "Нижняя пара показывает изменение результата при уточнении сетки.",
      "The lower pair illustrates how the result changes as the grid is refined.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .43),
    ),
  ],
  'i12ybKfYLA9ejb': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .08, .55, .68),
      "Вода пересекает границу контрольного объёма через вход.",
      "Water crosses the control-volume boundary through the inlet.",
      path: [Offset(0.27, 0.3), Offset(0.27, 0.45), Offset(0.27, 0.64)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.08, .43, .53, .98),
      "При положительном суммарном притоке количество воды внутри растёт.",
      "Positive net inflow increases the amount of water in the volume.",
      path: [Offset(0.25, 0.54), Offset(0.25, 0.7), Offset(0.25, 0.87)],
    ),
  ],
  'i16W4uk2vSuSRcE': [
    ApexStudyStep(
      Rect.fromLTRB(.04, .10, .51, .96),
      "Слева показано представление исходного изменения по отсчётам.",
      "The left panel depicts the original variation with sampled values.",
      sweep: Axis.horizontal,
      sweepBounds: (.16, .42),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .10, .98, .96),
      "Сравните размытие резкого перепада в схеме первого порядка справа.",
      "Compare the spreading of the sharp change in the first-order approximation on the right.",
      sweep: Axis.horizontal,
      sweepBounds: (.54, .79),
    ),
  ],
  'i1550zaVzXRWHb': [
    ApexStudyStep(
      Rect.fromLTRB(.03, .10, .52, .94),
      "Слева сравниваются исходная и восстановленная формы.",
      "The left panel compares the original and reconstructed profiles.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .43),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .10, .98, .94),
      "Справа найдите выбросы возле резкого перепада при аппроксимации высокого порядка.",
      "On the right, find overshoots near a sharp change in a higher-order approximation.",
      sweep: Axis.horizontal,
      sweepBounds: (.52, .79),
    ),
  ],
  'i1xOQ2z27KQuv7E': [
    ApexStudyStep(
      Rect.fromLTRB(.07, .12, .51, .88),
      "Схема первого порядка сглаживает резкий переход.",
      "The first-order scheme smears the sharp transition.",
      sweep: Axis.horizontal,
      sweepBounds: (.11, .44),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .12, .98, .88),
      "Более высокий порядок сохраняет резкость лучше, но может давать выбросы.",
      "Higher order preserves sharpness better but can produce overshoot.",
      sweep: Axis.horizontal,
      sweepBounds: (.55, .88),
    ),
  ],
  'i1xGjYiAmtZGxC': [
    ApexStudyStep(
      Rect.fromLTRB(.10, .01, .94, .49),
      "Сначала проследите переход на верхней панели.",
      "First follow the transition in the upper panel.",
      sweep: Axis.horizontal,
      sweepBounds: (.18, .61),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.10, .50, .94, .98),
      "На нижней панели ограничитель подавляет ложные колебания около перепада.",
      "In the lower panel the limiter suppresses spurious oscillations near the jump.",
      sweep: Axis.horizontal,
      sweepBounds: (.18, .61),
    ),
  ],
  'i1e5B8j7TUfhoG': [
    ApexStudyStep(
      Rect.fromLTRB(.22, .03, .90, .65),
      "Цилиндры расположены в одном ряду. Поршень движется вдоль оси своего цилиндра.",
      "The cylinders share one bank. Each piston travels along its cylinder axis.",
      path: [Offset(0.38, 0.49), Offset(0.38, 0.22)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.15, .40, .88, .98),
      "Шатун передаёт усилие вращающемуся кривошипу. Ход остальных поршней зависит от расположения кривошипов.",
      "The rod transmits force to the crank. The other pistons are phased by their crank throws.",
      path: [Offset(0.45, 0.55), Offset(0.46, 0.69), Offset(0.55, 0.78)],
    ),
  ],
  'i1V3Onn5dBvN78E': [
    ApexStudyStep(
      Rect.fromLTRB(.20, .08, .63, .86),
      "Одна группа поршней движется вдоль наклонной оси первого ряда.",
      "One group of pistons travels along the inclined axis of the first bank.",
      path: [Offset(0.39, 0.65), Offset(0.33, 0.33)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.41, .07, .90, .92),
      "У второй группы другая ось. Обе группы работают на общий коленвал.",
      "The other bank has a different axis. Both banks act on one crankshaft.",
      path: [Offset(0.48, 0.68), Offset(0.59, 0.47)],
    ),
  ],
  'i1XKWmA5ALmCVW': [
    ApexStudyStep(
      Rect.fromLTRB(.14, .10, .65, .96),
      "Один поршень движется в сторону от общей оси двигателя.",
      "One piston moves outward from the engine centreline.",
      path: [Offset(0.51, 0.69), Offset(0.3, 0.57)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.38, .10, .93, .95),
      "Противоположный поршень движется по другой стороне горизонтальной пары.",
      "Its opposite piston travels on the other side of the horizontal pair.",
      path: [Offset(0.52, 0.69), Offset(0.75, 0.81)],
    ),
  ],
  'i13zo39Fn23xe8E': [
    ApexStudyStep(
      Rect.fromLTRB(.14, .05, .86, .95),
      "Наклонные ряды сходятся к общему коленвалу.",
      "Inclined rows converge on a common crankshaft.",
      path: [Offset(0.47, 0.68), Offset(0.32, 0.45)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.15, .05, .89, .96),
      "У отдельных поршней свои оси хода. Сравните наклоны на разрезе.",
      "Individual pistons have their own travel axes. Compare the inclinations in section.",
      path: [Offset(0.58, 0.69), Offset(0.67, 0.39)],
    ),
  ],
  'i1SBFJhm7f0JD': [
    ApexStudyStep(
      Rect.fromLTRB(.03, .42, .50, .98),
      "Механический привод вращает роторы нагнетателя.",
      "A mechanical drive turns the supercharger rotors.",
      path: [Offset(0.13, 0.78), Offset(0.24, 0.84), Offset(0.36, 0.76)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.38, .06, .94, .92),
      "Роторы переносят воздух со стороны впуска к выходу под давлением.",
      "The rotors carry air from the inlet side to the pressurized outlet.",
      path: [Offset(0.43, 0.64), Offset(0.58, 0.52), Offset(0.83, 0.39)],
    ),
  ],
  'i1ZCPXWZxep56cc': [
    ApexStudyStep(
      Rect.fromLTRB(.10, .13, .88, .91),
      "Выхлопные газы вращают турбинное колесо.",
      "Exhaust gas turns the turbine wheel.",
      path: [Offset(0.6, 0.71), Offset(0.55, 0.59), Offset(0.5, 0.47)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.10, .13, .88, .91),
      "Общий вал приводит компрессор. Свежий воздух идёт отдельным путём.",
      "The shared shaft drives the compressor. Intake air uses a separate path.",
      path: [Offset(0.51, 0.48), Offset(0.46, 0.53), Offset(0.36, 0.68)],
    ),
  ],
  'i1bMThJoFljeLhB': [
    ApexStudyStep(
      Rect.fromLTRB(.10, .19, .58, .91),
      "Найдите ДВС, мотор-генератор и аккумулятор по подписям.",
      "Locate the engine, motor-generator and battery using the labels.",
    ),
    ApexStudyStep(
      Rect.fromLTRB(.26, .07, .93, .91),
      "Устройство распределения мощности связывает силовую установку и ведущие колёса. Режим определяет активную ветвь.",
      "The power split device connects the powertrain to the driven wheels. Operating mode determines the active branch.",
    ),
  ],
  'i1Ml89Y7ythnh': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "При трогании аккумулятор питает электромотор.",
      "When pulling away, the battery supplies the motor.",
      path: [
        Offset(0.7, 0.44),
        Offset(0.64, 0.48),
        Offset(0.59, 0.53),
        Offset(0.49, 0.66),
        Offset(0.44, 0.7),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Мотор создаёт тягу на колёсах. ДВС в показанном режиме выключен.",
      "The motor drives the wheels. The engine is off in this mode.",
      path: [Offset(0.44, 0.7), Offset(0.39, 0.73), Offset(0.4, 0.83)],
    ),
  ],
  'i1WStbKytF0LhhH': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "ДВС через механизм распределения приводит ведущие колёса.",
      "The engine drives the wheels through the power split device.",
      path: [
        Offset(0.37, 0.42),
        Offset(0.41, 0.55),
        Offset(0.42, 0.65),
        Offset(0.4, 0.8),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Часть мощности уходит по другой ветви к генератору.",
      "Part of the power goes along the other branch to the generator.",
      path: [
        Offset(0.41, 0.56),
        Offset(0.47, 0.5),
        Offset(0.52, 0.43),
        Offset(0.56, 0.47),
        Offset(0.59, 0.54),
      ],
    ),
  ],
  'i1GXrVhiFggA9W': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "При интенсивном разгоне ДВС передаёт мощность на ведущие колёса.",
      "Under strong acceleration, the engine supplies power to the driven wheels.",
      path: [
        Offset(0.37, 0.42),
        Offset(0.42, 0.55),
        Offset(0.43, 0.65),
        Offset(0.41, 0.8),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Аккумулятор одновременно питает мотор, добавляя электрическую тягу.",
      "The battery also feeds the motor, adding electric drive.",
      path: [
        Offset(0.7, 0.44),
        Offset(0.65, 0.47),
        Offset(0.59, 0.53),
        Offset(0.49, 0.65),
        Offset(0.44, 0.71),
        Offset(0.41, 0.8),
      ],
    ),
  ],
  'i1aP944GCETqW8E': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "При замедлении колёса вращают электрическую машину в режиме генератора.",
      "During deceleration, the wheels drive the electric machine as a generator.",
      path: [Offset(0.4, 0.82), Offset(0.42, 0.73), Offset(0.47, 0.68)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Электрическая энергия поступает в аккумулятор.",
      "Electrical energy flows to the battery.",
      path: [
        Offset(0.47, 0.68),
        Offset(0.56, 0.57),
        Offset(0.6, 0.54),
        Offset(0.65, 0.49),
        Offset(0.7, 0.44),
      ],
    ),
  ],
  'i1f0sCzsznQDtW': [
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Для подзарядки ДВС приводит генератор.",
      "For charging, the engine drives the generator.",
      path: [
        Offset(0.37, 0.42),
        Offset(0.41, 0.43),
        Offset(0.47, 0.39),
        Offset(0.52, 0.36),
        Offset(0.56, 0.44),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .12, .91, .89),
      "Генератор направляет электрическую энергию в аккумулятор.",
      "The generator supplies electrical energy to the battery.",
      path: [
        Offset(0.56, 0.44),
        Offset(0.6, 0.52),
        Offset(0.66, 0.46),
        Offset(0.7, 0.43),
      ],
    ),
  ],
  'i1jxYF7VfPJtvG': [
    ApexStudyStep(
      Rect.fromLTRB(.25, .13, .76, .72),
      "В последовательной схеме ДВС вращает генератор.",
      "In a series hybrid the engine drives the generator.",
      path: [Offset(0.41, 0.53), Offset(0.44, 0.45), Offset(0.44, 0.35)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.28, .15, .77, .88),
      "До колёс механически соединён только электромотор. Энергия от генератора передаётся электрически.",
      "Only the motor has a mechanical path to the wheels. Generator energy is transferred electrically.",
      path: [
        Offset(0.44, 0.35),
        Offset(0.53, 0.35),
        Offset(0.57, 0.35),
        Offset(0.56, 0.53),
        Offset(0.56, 0.74),
      ],
    ),
  ],
  'i1W5iDgcGWtYF': [
    ApexStudyStep(
      Rect.fromLTRB(.23, .13, .75, .92),
      "ДВС соединён с трансмиссией и может тянуть колёса механически.",
      "The engine is connected to the transmission and can drive the wheels mechanically.",
      path: [
        Offset(0.5, 0.36),
        Offset(0.5, 0.5),
        Offset(0.5, 0.61),
        Offset(0.5, 0.78),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.24, .12, .76, .88),
      "Электромотор добавляет момент в ту же механическую ветвь.",
      "The motor adds torque to the same mechanical branch.",
      path: [
        Offset(0.49, 0.24),
        Offset(0.44, 0.2),
        Offset(0.42, 0.32),
        Offset(0.43, 0.48),
        Offset(0.5, 0.55),
      ],
    ),
  ],
  'i1ajo2OdMFQpo': [
    ApexStudyStep(
      Rect.fromLTRB(.22, .13, .77, .94),
      "Планетарный механизм образует механический путь от ДВС к колёсам.",
      "The planetary power split device makes a mechanical path from the engine to the wheels.",
      path: [
        Offset(0.37, 0.53),
        Offset(0.48, 0.53),
        Offset(0.51, 0.56),
        Offset(0.51, 0.77),
      ],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.24, .12, .77, .85),
      "Вторая ветвь связывает генератор, аккумулятор и электрическую машину.",
      "The second branch connects the generator, battery and electric machine.",
      path: [
        Offset(0.49, 0.53),
        Offset(0.6, 0.53),
        Offset(0.61, 0.35),
        Offset(0.61, 0.25),
        Offset(0.52, 0.22),
      ],
    ),
  ],
  'i1CVXsDpT5GpUSH': [
    ApexStudyStep(
      Rect.fromLTRB(.22, .17, .69, .94),
      "Показана работа силы: груз перемещается вверх в направлении приложенного усилия.",
      "Work is illustrated by lifting a load in the direction of the applied force.",
      path: [Offset(0.42, 0.78), Offset(0.42, 0.35)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.22, .15, .90, .94),
      "При одинаковой работе меньшему времени выполнения соответствует большая мощность.",
      "The same work done in less time requires more power.",
    ),
  ],
  'i10754ClswR8qEE': [
    ApexStudyStep(
      Rect.fromLTRB(.18, .33, .85, .98),
      "В нижней мёртвой точке объём цилиндра максимален.",
      "At bottom dead centre the cylinder volume is greatest.",
    ),
    ApexStudyStep(
      Rect.fromLTRB(.18, .02, .85, .37),
      "В верхней мёртвой точке остаётся объём камеры. Степень сжатия — отношение максимального объёма к минимальному.",
      "At top dead centre the clearance volume remains. Compression ratio is maximum volume divided by minimum volume.",
    ),
  ],
  'i14arxFbejDrQ8c': [
    ApexStudyStep(
      Rect.fromLTRB(.17, .10, .87, .89),
      "Ведущая шестерня вращает корпус дифференциала.",
      "The drive pinion rotates the differential carrier.",
      path: [Offset(0.49, 0.28), Offset(0.51, 0.45)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.13, .28, .91, .91),
      "Сателлиты передают вращение полуосевой шестерне с одной стороны.",
      "The spider gears transmit rotation to the side gear on one side.",
      path: [Offset(0.5, 0.46), Offset(0.36, 0.57), Offset(0.22, 0.58)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.13, .28, .91, .91),
      "Вторая полуось может вращаться с другой скоростью.",
      "The other axle shaft can rotate at a different speed.",
      path: [Offset(0.5, 0.46), Offset(0.62, 0.58), Offset(0.78, 0.58)],
    ),
  ],
  'i1deL5K8cftXTdH': [
    ApexStudyStep(
      Rect.fromLTRB(.06, .06, .83, .95),
      "В повороте внешнее колесо проходит больший путь.",
      "The outer wheel follows a longer path through the turn.",
      path: [Offset(0.25, 0.53), Offset(0.38, 0.49), Offset(0.49, 0.36)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.15, .30, .91, .96),
      "Открытый дифференциал позволяет разницу скоростей. При потере сцепления одной шины доступная тяга ограничена.",
      "An open differential allows different speeds. If one tyre loses grip, available drive is limited.",
    ),
  ],
  'i1L4CJTrhbCbvW': [
    ApexStudyStep(
      Rect.fromLTRB(.09, .08, .90, .91),
      "Дифференциал позволяет колёсам проходить разные пути.",
      "The differential lets the wheels travel different distances.",
      path: [Offset(0.26, 0.49), Offset(0.38, 0.41), Offset(0.52, 0.59)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.12, .26, .92, .95),
      "Повышенное трение ограничивает избыточную разницу скоростей полуосей.",
      "Added friction limits excessive axle-speed difference.",
    ),
  ],
  'i1JHJuKQhAmq77c': [
    ApexStudyStep(
      Rect.fromLTRB(.19, .05, .84, .79),
      "Нажатие педали создаёт давление в главном тормозном цилиндре.",
      "Pressing the pedal builds pressure in the master cylinder.",
      path: [Offset(0.54, 0.31), Offset(0.48, 0.4), Offset(0.4, 0.49)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.08, .24, .93, .94),
      "Гидравлические магистрали передают давление к колёсным тормозам.",
      "Hydraulic lines transmit pressure to the wheel brakes.",
      path: [Offset(0.43, 0.49), Offset(0.56, 0.56), Offset(0.71, 0.54)],
    ),
  ],
  'i1zhvFQ1Noh8AEE': [
    ApexStudyStep(
      Rect.fromLTRB(.09, .04, .95, .53),
      "Сравните перемещение колеса над неровностью в верхнем примере.",
      "Compare wheel movement over the bump in the upper example.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .86),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.09, .49, .95, .97),
      "С меньшей неподрессоренной массой колесо легче следует профилю дороги.",
      "With less unsprung mass the wheel can follow the road profile more readily.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .86),
    ),
  ],
  'i1nWmE2CM0SJRb': [
    ApexStudyStep(
      Rect.fromLTRB(.08, .05, .94, .52),
      "В верхнем примере показано продольное перемещение колеса относительно кузова.",
      "The upper example shows longitudinal wheel displacement relative to the body.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .84),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.08, .50, .94, .97),
      "Сравните другой вариант: речь о реакции на тягу и торможение, а не о вертикальном ходе на кочке.",
      "Compare the other case. It shows response to drive and braking, rather than vertical bump travel.",
      sweep: Axis.horizontal,
      sweepBounds: (.14, .84),
    ),
  ],
  'i1RycdC826eXG': [
    ApexStudyStep(
      Rect.fromLTRB(.03, .18, .64, .91),
      "При открытом впускном клапане газ проходит из канала в цилиндр.",
      "With the intake valve open, gas passes from the port into the cylinder.",
      path: [Offset(0.18, 0.4), Offset(0.32, 0.45), Offset(0.44, 0.54)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.41, .17, .98, .91),
      "При открытом выпускном клапане газ выходит через выпускной канал.",
      "With the exhaust valve open, gas leaves through the exhaust port.",
      path: [Offset(0.53, 0.55), Offset(0.63, 0.47), Offset(0.85, 0.42)],
    ),
  ],
  'i1eMPSB3scycCTB': [
    ApexStudyStep(
      Rect.fromLTRB(.09, .08, .83, .95),
      "Поток подходит к рабочему колесу компрессора.",
      "Flow approaches the compressor wheel.",
      path: [Offset(0.25, 0.66), Offset(0.36, 0.57), Offset(0.4, 0.53)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.26, .07, .95, .91),
      "Затем поток направляется к выходу через корпус. Разрез сохраняет геометрию каналов.",
      "Flow then heads toward the outlet through the housing. The cutaway shows the passage geometry.",
      path: [
        Offset(0.43, 0.53),
        Offset(0.52, 0.44),
        Offset(0.64, 0.39),
        Offset(0.75, 0.37),
      ],
    ),
  ],
  'i1YZXCLWWCeIMSH': [
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "При заданной скорости большое передаточное число главной передачи требует более высоких оборотов.",
      "At a given road speed, higher final-drive gearing produces higher engine RPM.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "Вертикальный срез сравнивает все передачи при одной скорости. Оси и номера берутся из оригинала.",
      "The cursor compares every gear at the same road speed using the source axes and gear labels.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
  ],
  'i1Mw0EApRvdJI': [
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "Меньшее передаточное число снижает обороты двигателя при той же скорости.",
      "A lower final-drive ratio reduces engine RPM at the same speed.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "На одной передаче проследите связь роста скорости и оборотов до конца линии.",
      "Follow the speed and RPM relationship to the end of one gear line.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
  ],
  'i17Y8uS7VM1E2cc': [
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "В близких передачах переход на следующую ступень даёт меньший провал оборотов.",
      "Close ratios reduce the RPM drop on an upshift.",
      sweep: Axis.horizontal,
      sweepBounds: (.29, .66),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "Расстояние между линиями при одной скорости показывает разницу оборотов.",
      "The separation between lines at one speed shows the RPM difference.",
      sweep: Axis.horizontal,
      sweepBounds: (.29, .66),
    ),
  ],
  'i1pk3hTcqk4QYz': [
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "У разнесённых ступеней обороты при переходе между соседними передачами меняются сильнее.",
      "Wide spacing yields a larger RPM change on adjacent shifts.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.23, .14, .77, .88),
      "Сравните соседние линии на одной скорости по исходной шкале.",
      "Compare adjacent gear lines at the same speed on the source scale.",
      sweep: Axis.horizontal,
      sweepBounds: (.32, .70),
    ),
  ],
  'i1e2eQMrK0TclEE': [
    ApexStudyStep(
      Rect.fromLTRB(.05, .11, .49, .90),
      "Пока пакеты фрикционов не прижаты, полуоси могут вращаться с разной скоростью.",
      "With clutch packs released, the axle shafts can turn at different speeds.",
      path: [Offset(0.2, 0.54), Offset(0.35, 0.54)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.51, .11, .96, .90),
      "Прижатые фрикционы увеличивают связь полуосей и ограничивают разницу скоростей.",
      "Clamping the packs couples the shafts more strongly and limits their speed difference.",
      path: [Offset(0.7, 0.36), Offset(0.7, 0.54)],
    ),
  ],
  'i1GdLIU6KXPVHz': [
    ApexStudyStep(
      Rect.fromLTRB(.16, .03, .85, .94),
      "Пунктир показывает исходную вертикаль, относительно которой читается угол колеса.",
      "The dotted line is the vertical reference for the wheel angle.",
      path: [Offset(0.33, 0.14), Offset(0.33, 0.8)],
    ),
    ApexStudyStep(
      Rect.fromLTRB(.16, .03, .91, .94),
      "Крен меняет ориентацию кузова. Сравните её с положением шины у дорожной поверхности.",
      "Roll changes the body orientation. Compare it with the tyre position at the road.",
      path: [Offset(0.34, 0.13), Offset(0.54, 0.29), Offset(0.63, 0.58)],
    ),
  ],
  'i1I4pF7YnJyz5z': [
    ApexStudyStep(
      Rect.fromLTRB(.25, .12, .90, .88),
      "Скорость откладывается по вертикали, обороты по горизонтали. На одной частоте разные передачи дают разную скорость.",
      "Speed is on the vertical axis and RPM on the horizontal. At the same RPM each gear gives a different speed.",
      sweep: Axis.horizontal,
      sweepBounds: (.25, .89),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.25, .12, .90, .88),
      "Для переключения сравнивают обороты до и после на одной скорости, используя горизонтали исходного графика.",
      "For a shift, compare RPM before and after at the same road speed using a horizontal line on the source chart.",
      sweep: Axis.vertical,
      sweepBounds: (.13, .88),
    ),
  ],
  'i1t6DlDmecfAd': [
    ApexStudyStep(
      Rect.fromLTRB(.25, .12, .90, .88),
      "Скоростная настройка меняет наклон отдельных линий передач.",
      "High-speed gearing changes the slopes of the individual gear lines.",
      sweep: Axis.horizontal,
      sweepBounds: (.25, .90),
    ),
    ApexStudyStep(
      Rect.fromLTRB(.25, .12, .90, .88),
      "Сравните, какую скорость дают разные передачи при одинаковых оборотах. В исходном графике видны все ступени.",
      "Compare speeds at one RPM across the labelled gears on the original chart.",
      sweep: Axis.horizontal,
      sweepBounds: (.25, .90),
    ),
  ],
};
