module T18251a where

import Prelude  -- prelude-imports: no dump; list the names by hand

pairs (xs @ (_:xs')) = zip xs xs'
