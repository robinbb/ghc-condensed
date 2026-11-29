module T9693 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

stuff = do
  -- let x = mkName "X"
  x <- newName "X"
  sequence $ [dataD (return []) x [] Nothing [
      normalC x []
    ] []]
