{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module UncurryNamed where

import Data.Tuple (uncurry)

unc :: (_a -> _b -> _c) -> (_a, _b) -> _c
unc = uncurry
