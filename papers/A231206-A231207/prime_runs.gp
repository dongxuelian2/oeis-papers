\\ Recompute each greedy choice using PARI's rigorous primality decision.
\\ Each row gives j, S_j, a(j), a(S_j), and the entire prime p_j.
runs(count) = {
  my(a = List([2]), used = Map(), first = 1, q = 2, left = 1, t, y);
  my(rejected = 0, longest = 0);
  mapput(used, 2, 1);
  for (j = 1, count,
    while (left,
      t = first;
      while (1,
        if (!mapisdefined(used, t),
          y = q * 10^#digits(t) + t;
          if (left > 1 || isprime(y), break);
          rejected++
        );
        t++
      );
      listput(a, t);
      mapput(used, t, 1);
      while (mapisdefined(used, first), first++);
      q = y;
      left--
    );
    longest = max(longest, #digits(q));
    print(j, " ", #a, " ", a[j], " ", t, " ", q);
    q = 0;
    left = a[j+1]
  );
  if (count == 120 && (#a != 7471 || t != 7571 || rejected != 92101 || longest != 756),
    error("decimal checkpoints")
  );
}
runs(120);
quit()
