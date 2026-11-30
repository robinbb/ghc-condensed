-- | NamedDefaults don't affect ExtendedDefaultRules and OverloadedStrings.

{-# LANGUAGE Haskell2010, ExtendedDefaultRules, NamedDefaults, OverloadedStrings #-}

import Control.Monad ((>>))
import Data.String (fromString)
import Data.Monoid (Monoid(mempty))
import System.IO (print)
import Data.Foldable (fold)

main = do
  print (fold mempty)
  print "I'm a String"
