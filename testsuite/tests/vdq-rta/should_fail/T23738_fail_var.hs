{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TypeAbstractions #-}

module T23738_fail_var where

import Prelude  -- prelude-imports: no dump; list the names by hand

vfun :: forall (a :: k) -> ()
vfun (type _) = ()

f :: Int -> ()
f a = vfun a