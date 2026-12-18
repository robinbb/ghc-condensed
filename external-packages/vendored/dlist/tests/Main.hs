{-# LANGUAGE CPP #-}

-- CPP: GHC >= 7.8 for Safe Haskell
{-# LANGUAGE Safe #-}

--------------------------------------------------------------------------------

-- | Test runner.
module Main (main) where

import Control.Monad ((>>))

import System.IO (IO)

--------------------------------------------------------------------------------

import qualified DListProperties
-- CPP: GHC >= 8 for DNonEmpty
import qualified DNonEmptyProperties
import qualified OverloadedStrings

--------------------------------------------------------------------------------

main :: IO ()
main = do
  DListProperties.test
-- CPP: GHC >= 8 for DNonEmpty
  DNonEmptyProperties.test
  OverloadedStrings.test
