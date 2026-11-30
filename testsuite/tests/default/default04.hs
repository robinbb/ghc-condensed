{-# LANGUAGE NamedDefaults #-}
{-# LANGUAGE OverloadedStrings #-}

import Data.String (fromString)
import Data.Function (($))
import Data.Semigroup (Semigroup((<>)))
import System.IO (print)
main = print $ "hello" <> " world."
