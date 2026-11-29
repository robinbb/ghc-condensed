{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_lam_arg where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: forall (a :: k) -> ()
f (type _) = ()

x = f (\_ -> _)