{-# LANGUAGE NoTypeAbstractions #-}

module T23501_fail_ext where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Const a _ = a

type F k (_ :: k) = k
