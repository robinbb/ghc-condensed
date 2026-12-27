-- !!! The prefix negate operator: a minus with no space after it, which
-- !!! binds tighter than any operator

-- Make sure the parsing is actually the correct
-- one by running this after it's compiled.

import Data.Eq ((==))
import Control.Monad ((>>))
import Prelude (fromInteger, negate)
import Prelude (error)
import Data.Bool (Bool(True))
import System.IO (print)
import Data.Function (const)
import Prelude (Num((*), (+), abs), undefined, (^))
import qualified Prelude (Num((-)))
negatedExpression = -(3 + 4)

-- Without the parentheses this is an error: see rnfail017
negatedTightlyBinding = -(3^4)

negatedNonSection = (-3)

-- With a space, a section of subtraction
minusSection = let x - y = x Prelude.- y in (- 3) 4

negatedArgument = (abs -3, let x = 4 in abs -x)

negatedNonSectionWithHighPrecedenceOp =
  let { f = (+); infix 9 `f` } in ( -(3 `f` 4) )

negatedNonSectionWithLowPrecedenceOp =
  let { f = (+); infix 1 `f` } in ( -3 `f` 4 )

negatedRightHandSide =
-- The operator may bind tighter than a binary minus, as in 3 * -4
  let { f = (+); infix 1 `f` } in ( 3 `f` -4, 3 * -4 )


-- each (-) below is local: no imported one is in scope to shadow
subtractionNotNegation = let x - y = x Prelude.- y in 3 - 4

negativePattern =
    case -3 of { (-3) ->
    case -4 of { -4 ->
    True } }  -- exhaustive: the checker sees a literal

subtractionNotNegationPattern =
    -- defines infix '-'
    let { 3 - 4 = True; _ - _ = error "(-): unexpected arguments" } in (3 - 4)

precedenceOfNegationCantBeChanged =
    let { (-) = undefined; infix 9 - } in const (-3 * 4) (-)

negationCantBeQualified =
    (Prelude.-3) 4

main = do
  print negatedExpression
  print negatedTightlyBinding
  print negatedNonSection
  print minusSection
  print negatedArgument
  print negatedNonSectionWithHighPrecedenceOp
  print negatedNonSectionWithLowPrecedenceOp
  print negatedRightHandSide
  print subtractionNotNegation
  print negativePattern
  print subtractionNotNegationPattern
  print precedenceOfNegationCantBeChanged
  print negationCantBeQualified

