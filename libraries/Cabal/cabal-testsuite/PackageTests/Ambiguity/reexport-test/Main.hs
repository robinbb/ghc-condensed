module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified PDupe
import qualified QDupe

main = putStrLn (PDupe.pkg ++ " " ++ QDupe.pkg)
