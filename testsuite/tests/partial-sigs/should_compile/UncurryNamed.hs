{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module UncurryNamed where

import Prelude

unc :: (_a -> _b -> _c) -> (_a, _b) -> _c
unc = uncurry
