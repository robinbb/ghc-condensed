{-# LANGUAGE NamedDefaults #-}

import Data.Monoid (Monoid(mempty))
import Text.Show (Show)
import System.IO (print)
default Show (())

main = print mempty
