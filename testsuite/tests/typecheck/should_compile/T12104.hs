{-# LANGUAGE TypeFamilies, UndecidableInstances #-}

module T12104 where

import GHC.TypeLits

type family F a where
  F _ = TypeError (Text "error")

err :: F ()
err = ()
