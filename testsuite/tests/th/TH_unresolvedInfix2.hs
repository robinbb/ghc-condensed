module TH_unresolvedInfix2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

infixl 6 :+

data Tree = N
  | Tree :+ Tree 
  | Tree :* Tree 

$(return [])

-- Should fail
expr = $( let plus = conE '(:+)
              n = conE 'N
          in infixE Nothing plus (Just $ uInfixE n plus n) )
