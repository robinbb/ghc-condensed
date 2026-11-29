{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE StaticPointers #-}

-- | A test of static forms in TH quotations.
module Main(main) where

import Data.Function (($))
import Data.String (String)
import System.IO (print)

import GHC.StaticPtr

main = print $ deRefStaticPtr $([| static g :: StaticPtr String |])

g = "found"
