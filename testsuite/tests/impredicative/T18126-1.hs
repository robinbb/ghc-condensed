{-# LANGUAGE TypeApplications, QuantifiedConstraints #-}

module Foo where

import Prelude

import Control.Monad
import GHC.Stack

wcs :: HasCallStack => ( HasCallStack => a ) -> a
wcs _ = error "urk"

info :: IO ()
info  = wcs $ (when True $ return ())
