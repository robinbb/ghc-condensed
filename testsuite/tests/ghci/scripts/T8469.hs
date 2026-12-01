module T8469 where

import T8469a (F)

-- the family's instance must show in :info; an unused import is an error
type U = F ()
