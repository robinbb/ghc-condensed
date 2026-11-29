{-# LANGUAGE ImplicitParams, TypeApplications, QuantifiedConstraints, ImpredicativeTypes #-}

module Foo where

import Data.Bool (Bool(True))
import Data.Function (($))
import System.IO (IO)
import Prelude (error)

import Control.Monad
import GHC.Stack

wcs :: (?callStack :: CallStack) => ( (?callStack :: CallStack) => a ) -> a
wcs x = error "urk"

info :: IO ()
info  = wcs $ (when True $ return ())
