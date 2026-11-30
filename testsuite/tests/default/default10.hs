-- | NamedDefaults doesn't interfere with traditional unnamed default combined with ExtendedDefaultRules and
-- OverloadedStrings.

{-# LANGUAGE Haskell2010, NamedDefaults, ExtendedDefaultRules, OverloadedStrings #-}

import Control.Monad ((>>))
import Data.String (fromString)
import Data.Int (Int)
import Data.String (String)
import System.IO (print)
import Prelude (Double)
default (Int, Double, String)

main = do
  print []
  print "I'm a String"
