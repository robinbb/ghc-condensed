{-# LANGUAGE CPP #-}
module Bench (
    Benchmark,
    bench,
    bgroup,
    nf,
    whnf,
    env,
    defaultMain,
    Benchmarkable,
) where

import Prelude  -- prelude-imports: no dump; list the names by hand

#ifdef MIN_VERSION_criterion
import Criterion.Main
#else
import Test.Tasty.Bench
#endif
