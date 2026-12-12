{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_bang_pat where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: forall (a :: k) -> ()
f !_x = ()