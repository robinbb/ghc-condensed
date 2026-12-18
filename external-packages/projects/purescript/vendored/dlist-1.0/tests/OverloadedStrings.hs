{-# LANGUAGE CPP #-}

-- CPP: GHC >= 7.8 for Safe Haskell
{-# LANGUAGE Safe #-}

{-# LANGUAGE OverloadedStrings #-}

--------------------------------------------------------------------------------

-- | Tests using the OverloadedStrings language extension.
module OverloadedStrings (test) where

import Control.Monad ((>>))
import Data.String (fromString)

import Data.Function (($))
import System.IO (IO, print)

--------------------------------------------------------------------------------

import qualified Data.DList as DList
-- CPP: GHC >= 8 for DNonEmpty
import qualified Data.DList.DNonEmpty as DNonEmpty

--------------------------------------------------------------------------------

test :: IO ()
test = do
  print $ "OverloadedStrings for DList:     " `DList.append` "success"
-- CPP: GHC >= 8 for DNonEmpty
  print $ "OverloadedStrings for DNonEmpty: " `DNonEmpty.append` "success"
