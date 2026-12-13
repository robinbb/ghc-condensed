-- Case for no explicit mention but usage
module ExportWarnings2 (foo, U) where

import ExportWarnings_aux
import ExportWarnings_aux2
foo = x
type U = V