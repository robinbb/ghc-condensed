{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module Either where

import Data.Either (Either(Left, Right))

barry :: _a -> (_b _a, _b _)
barry x = (Left "x", Right x)
