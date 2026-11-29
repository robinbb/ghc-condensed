{-# LANGUAGE NamedWildCards #-}
module InstantiatedNamedWildcardsInConstraints where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: (Enum _a, _) => _a -> (String, b)
foo x = (show (succ x), x)
