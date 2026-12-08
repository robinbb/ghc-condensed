{-# LANGUAGE Haskell2010 #-}
-- reExport is exported through `module A`: a duplicate export is an error
module B ( module A, test, X(..) ) where
import Prelude
import A ( A(..), test2, reExport, X(..) )

-- | This link shouldn't work: 'other'.
--   These links should work: 'A.other', 'Data.List.sortBy', 'test2', 'A.test2', 'Data.Maybe.fromMaybe'.
--   Module link: "Prelude".
test :: Int
test = 1
