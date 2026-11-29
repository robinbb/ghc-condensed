{-# LANGUAGE LinearTypes #-}
module LinearPatternGuardWildcard where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- See #18439

unsafeConsume :: a %1 -> ()
unsafeConsume x | _ <- x = ()
