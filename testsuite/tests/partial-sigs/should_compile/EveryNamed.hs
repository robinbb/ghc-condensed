{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module EveryNamed where

import Prelude

every :: (_a -> Bool) -> [_a] -> Bool
every _ [] = True
every p (x:xs) = p x && every p xs
