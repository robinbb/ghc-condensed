module A where

import Prelude (fromInteger)

import Data.List (map)
import Text.Show (Show(show))

import PluginFilteredExport

x = map show [1,2,3]

_k = keep  -- an unused import is an error; map must not leak from the import
