{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module GenNamed where

import Data.Bool (not)

bar :: _a -> _a
bar x = not x
