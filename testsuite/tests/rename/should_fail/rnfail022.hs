-- !!! Check that 'qualified' doesn't bring the unqual'ed name into scope.
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Data.List as L ( intersperse )

x = L.intersperse

y = intersperse

