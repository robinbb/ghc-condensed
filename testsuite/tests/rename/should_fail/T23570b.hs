{-# OPTIONS_GHC -Wdodgy-imports #-}

module T23570b where

import T23570_aux (T(..))

-- the import above is the test; an unused import is an error
type U = T ()
