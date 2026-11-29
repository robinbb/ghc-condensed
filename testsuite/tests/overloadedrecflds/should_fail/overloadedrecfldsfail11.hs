{-# OPTIONS_GHC -Werror #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import OverloadedRecFldsFail11_A

main = print (foo (MkS True :: S))
