{-# LANGUAGE PackageImports #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified "p" Dupe as PDupe
import qualified "q" Dupe as QDupe

main = putStrLn (PDupe.pkg ++ " " ++ QDupe.pkg)

