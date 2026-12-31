module A where

import Prelude

import PluginFilteredExport

x = map show [1,2,3]

_k = keep  -- an unused import is an error; map must not leak from the import
