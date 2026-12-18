import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import Data.List (isInfixOf)
import System.Exit

mkResult :: String -> Result
mkResult = Result ExitSuccess "run"

main = cabalTest . recordMode RecordMarked $ do
  let say = recordHeader . pure

  msg <- readFileVerbatim "msg.expect.txt"
  let out = mkResult msg
  let msgSingle = lineBreaksToSpaces msg

  say "Multiline string marking:"
  mapM_ say (lines . delimitLines $ encodeLf msg)
  assertOn isInfixOf multilineNeedleHaystack msg out
  assertOutputContains msg out

  assertOutputMatches "^When.*from:$" out
  assertOutputMatches "no[-]{1,1}pkg-here" out

  assertOutputMatches "else\\.project" out
  assertOutputMatches "else\\/else" out

  assertOutputMatches "^The f[lo]{4,}wing[[:space:]]errors[ ]{1,1}occurred[:]*$" out

  assertOutputMatches " errors " out
  assertOutputDoesNotMatch " error " out

  assertOutputMatches "[[:space:]]+errors[[:space:]]+" out
  assertOutputDoesNotMatch "[[:space:]]+error[[:space:]]+" out

  say "Pseudo multiline string marking:"
  mapM_ say (lines . delimitLines $ encodeLf msgSingle)
  assertOn isInfixOf multilineNeedleHaystack{expectNeedleInHaystack = False} msgSingle out
  assertOutputDoesNotContain msgSingle out

  return ()
