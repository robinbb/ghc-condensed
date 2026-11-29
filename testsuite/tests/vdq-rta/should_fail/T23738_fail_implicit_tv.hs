{-# LANGUAGE RequiredTypeArguments #-}

module T23738_fail_implicit_tv where

import Prelude  -- prelude-imports: no dump; list the names by hand

vfun :: forall (a :: k) -> ()
vfun (type _) = ()

rNothing = vfun (Nothing :: Maybe a)
rLeft = vfun (Left :: a -> Either a b)