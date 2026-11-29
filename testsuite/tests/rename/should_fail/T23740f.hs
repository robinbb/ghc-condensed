{-# LANGUAGE RequiredTypeArguments #-}

module T23740f where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy

p :: () -> forall (a :: id). Proxy a
p () = Proxy