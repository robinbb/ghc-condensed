{-# LANGUAGE PartialTypeSignatures #-}
module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import Data.Proxy

foo :: forall (a :: Type)
              (f :: forall (x :: a). Proxy x -> Type).
       Proxy f -> ()
foo (_ :: _) = ()
