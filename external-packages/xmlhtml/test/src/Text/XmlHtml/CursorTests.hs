{-# LANGUAGE OverloadedStrings         #-}

module Text.XmlHtml.CursorTests (cursorTests) where

import Control.Monad ((>>), (>>=))
import Data.String (fromString)
import Prelude (fromInteger, negate)
import Prelude (error)

import Data.List (all, map)
import Data.Bool (Bool(False, True), not)
import Data.Function (const, ($), (.))
import Control.Monad (Monad(return), (=<<))
import Data.Eq (Eq((/=), (==)))

import           Data.Maybe
import           Test.Hspec
import           Test.HUnit hiding (Test, Node)
import           Text.XmlHtml
import           Text.XmlHtml.Cursor
import           Text.XmlHtml.TestCommon

------------------------------------------------------------------------------
-- Tests of navigating with the Cursor type ----------------------------------
------------------------------------------------------------------------------

cursorTests :: Spec
cursorTests = do
    testIt   "fromNodeAndCurrent     " $ fromNodeAndCurrent
    testIt   "fromNodesAndSiblings   " $ fromNodesAndSiblings
    testIt   "leftSiblings           " $ leftSiblings
    testIt   "emptyFromNodes         " $ emptyFromNodes
    testIt   "cursorNEQ              " $ cursorNEQ
    it       "cursorNavigation       " $ cursorNavigation
    it       "cursorSearch           " $ cursorSearch
    it       "cursorMutation         " $ cursorMutation
    it       "cursorInsertion        " $ cursorInsertion
    it       "cursorDeletion         " $ cursorDeletion

fromNodeAndCurrent :: Bool
fromNodeAndCurrent = all (\n -> n == current (fromNode n)) ns
    where ns = [
            TextNode "foo",
            Comment "bar",
            Element "foo" [] [],
            Element "root" [] [
                TextNode "foo",
                Comment "bar",
                Element "foo" [] []
                ]
            ]

fromNodesAndSiblings :: Bool
fromNodesAndSiblings = n == siblings (fromJust $ fromNodes n)
    where n = [
            TextNode "foo",
            Comment "bar",
            Element "foo" [] [],
            Element "root" [] [
                TextNode "foo",
                Comment "bar",
                Element "foo" [] []
                ]
            ]

leftSiblings :: Bool
leftSiblings = fromJust $ do
        r <- do
            c1 <- fromNodes n
            c2 <- right c1
            c3 <- right c2
            return c3
        return (n == siblings r)
    where n = [
            TextNode "foo",
            Comment "bar",
            Element "foo" [] [],
            Element "root" [] [
                TextNode "foo",
                Comment "bar",
                Element "foo" [] []
                ]
            ]

emptyFromNodes :: Bool
emptyFromNodes = isNothing (fromNodes [])

cursorNEQ :: Bool
cursorNEQ = let a = fromNode (Element "a" [] [])
                b = fromNode (Element "b" [] [])
            in  a /= b

-- Sample node structure for running cursor tests.
cursorTestTree :: Node
cursorTestTree = Element "department" [("code", "A17")] [
    Element "employee" [("name", "alice")] [
        Element "address" [] [
            TextNode "124 My Road"
            ],
        Element "phone" [] [
            TextNode "555-1234"
            ]
        ],
    Element "employee" [("name", "bob")] [
        Comment "My best friend",
        Element "address" [] [
            TextNode "123 My Road"
            ],
        Element "temp" [] []
        ],
    Element "employee" [("name", "camille")] [
        Element "phone" [] [
            TextNode "800-888-8888"
            ]
        ]
    ]

cursorNavigation :: Assertion
cursorNavigation = do
    let r = fromNode cursorTestTree

    let e1 = case firstChild r of { Just e1' -> e1'; _ -> error "cursorNavigation: unexpected value" }
    let e2 = case getChild 1 r of { Just e2' -> e2'; _ -> error "cursorNavigation: unexpected value" }
    let e3 = case lastChild r of { Just e3' -> e3'; _ -> error "cursorNavigation: unexpected value" }

    assertBool "rootElem" $ isElement (current r)
    assertBool "parent of root" $ isNothing (parent r)

    assertBool "getChild bounds" $ isNothing (getChild 3 r)
    assertBool "getChild negative bounds" $ isNothing (getChild (-1) r)
    assertBool "firstChild"      $
        getAttribute "name" (current e1) == Just "alice"
    assertBool "childAt 1 "      $
        getAttribute "name" (current e2) == Just "bob"
    assertBool "lastChild "      $
        getAttribute "name" (current e3) == Just "camille"

    do let a = case lastChild e2 of { Just a' -> a'; _ -> error "cursorNavigation: unexpected value" }
       assertBool "firstChild on empty element" $ isNothing (firstChild a)
       assertBool "getChild on empty element"   $ isNothing (getChild 0 a)
       assertBool "lastChild on empty element"  $ isNothing (lastChild a)

    do let a = case right e1 of { Just a'' -> a''; _ -> error "cursorNavigation: unexpected value" }
       let b = case right a of { Just b' -> b'; _ -> error "cursorNavigation: unexpected value" }
       assertBool "two paths #1" $ a == e2
       assertBool "two paths #2" $ b == e3
       assertBool "right off end" $ isNothing (right b)

       let c = case left e3 of { Just c' -> c'; _ -> error "cursorNavigation: unexpected value" }
       let d = case left e2 of { Just d' -> d'; _ -> error "cursorNavigation: unexpected value" }
       assertBool "two paths #3" $ c == e2
       assertBool "two paths #4" $ d == e1
       assertBool  "left off end" $ isNothing (left d)

    do let r1 = case parent e2 of { Just r1' -> r1'; _ -> error "cursorNavigation: unexpected value" }
       assertEqual "child -> parent" (current r) (current r1)

    do let cmt = case firstChild e2 of { Just cmt' -> cmt'; _ -> error "cursorNavigation: unexpected value" }
       assertBool  "topNode"  $ tagName (topNode cmt) == Just "department"
       assertBool  "topNodes" $ map tagName (topNodes cmt) == [ Just "department" ]

       assertBool "first child of comment" $ isNothing (firstChild cmt)
       assertBool "last  child of comment" $ isNothing (lastChild cmt)

    do assertBool "nextDF down" $ nextDF r == Just e1

       let cmt = case firstChild e2 of { Just cmt'' -> cmt''; _ -> error "cursorNavigation: unexpected value" }
       assertBool "nextDF right" $ nextDF cmt == right cmt

       let em = case lastChild e2 of { Just em' -> em'; _ -> error "cursorNavigation: unexpected value" }
       assertBool "nextDF up-right" $ nextDF em == Just e3
       
       let pelem = case lastChild e3 of { Just pelem' -> pelem'; _ -> error "cursorNavigation: unexpected value" }
       let ptext = case lastChild pelem of { Just ptext' -> ptext'; _ -> error "cursorNavigation: unexpected value" }
       assertBool "nextDF end" $ isNothing (nextDF ptext)


cursorSearch :: Assertion
cursorSearch = do
    let r = fromNode cursorTestTree

    let e1 = case findChild isFirst r of { Just e1' -> e1'; _ -> error "cursorSearch: unexpected value" }
    let e2 = case findChild ((==(Just "bob")) . getAttribute "name" .  current) r of { Just e2' -> e2'; _ -> error "cursorSearch: unexpected value" }
    let e3 = case findChild isLast r of { Just e3' -> e3'; _ -> error "cursorSearch: unexpected value" }

    assertBool "findChild isFirst" $
        getAttribute "name" (current e1) == Just "alice"
    assertBool "findChild" $
        getAttribute "name" (current e2) == Just "bob"
    assertBool "findChild isLast" $
        getAttribute "name" (current e3) == Just "camille"

    assertBool "findLeft Just" $ findLeft (const True) e2 == Just e1
    assertBool "findLeft Nothing" $ findLeft (const False) e2 == Nothing
    assertBool "findRight Just" $ findRight (const True) e2 == Just e3
    assertBool "findRight Nothing" $ findRight (const False) e2 == Nothing
    assertBool "findRec" $ findRec (not . hasChildren) r == (firstChild =<< firstChild e1)

    assertBool "isChild true" $ isChild e1
    assertBool "isChild false" $ not $ isChild r
    assertBool "getNodeIndex" $ getNodeIndex e2 == 1


cursorMutation :: Assertion
cursorMutation = do
    let r = fromNode cursorTestTree

    let e1 = case firstChild r of { Just e1'' -> e1''; _ -> error "cursorMutation: unexpected value" }
    let e2 = case right e1 of { Just e2'' -> e2''; _ -> error "cursorMutation: unexpected value" }
    let e3 = case lastChild r of { Just e3'' -> e3''; _ -> error "cursorMutation: unexpected value" }

    do let cmt = case firstChild e2 of { Just cmt'' -> cmt''; _ -> error "cursorMutation: unexpected value" }
       let cmt'     = setNode (Comment "Not my friend any more") cmt
       let e2' = case parent cmt' of { Just e2''' -> e2'''; _ -> error "cursorMutation: unexpected value" }
       assertBool "setNode" $ current e2' ==
            Element "employee" [("name", "bob")] [
                Comment "Not my friend any more",
                Element "address" [] [
                    TextNode "123 My Road"
                    ],
                Element "temp" [] []
                ]

    do let e1' = modifyNode (setAttribute "name" "bryan") e1
       let n   = current e1'
       assertBool "modifyNode" $ getAttribute "name" n == Just "bryan"

    do let myModifyM = return . setAttribute "name" "chelsea"
       e3' <- modifyNodeM myModifyM e3
       let n   = current e3'
       assertBool "modifyNode" $ getAttribute "name" n == Just "chelsea"


cursorInsertion :: Assertion
cursorInsertion = do
    let r            = fromNode cursorTestTree
    let alice = case firstChild r of { Just alice' -> alice'; _ -> error "cursorInsertion: unexpected value" }
    let bob = case getChild 1 r of { Just bob' -> bob'; _ -> error "cursorInsertion: unexpected value" }
    let camille = case lastChild r of { Just camille' -> camille'; _ -> error "cursorInsertion: unexpected value" }

    let fred = Element "employee" [("name", "fred")] []

    -- Stock insertLeft
    do let ins    = insertLeft fred bob
       assertBool "insertLeft leaves cursor" $
            getAttribute "name" (current ins) == Just "bob"

       let a = case findLeft isFirst ins of { Just a' -> a'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertLeft 1" $
            getAttribute "name" (current a) == Just "alice"

       let b = case right a of { Just b' -> b'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertLeft 2" $
            getAttribute "name" (current b) == Just "fred"

       let c = case right b of { Just c' -> c'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertLeft 3" $
            getAttribute "name" (current c) == Just "bob"

       let d = case right c of { Just d' -> d'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertLeft 4" $
            getAttribute "name" (current d) == Just "camille"

    -- insertLeft on first child
    do let ins    = insertLeft fred alice
       assertBool "insertLeft firstChild" $
            getAttribute "name" (current ins) == Just "alice"

       let a = case findLeft isFirst ins of { Just a'' -> a''; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertLeft firstChild 1" $
            getAttribute "name" (current a) == Just "fred"

    -- Stock insertRight
    do let ins    = insertRight fred alice
       assertBool "insertRight leaves cursor" $
            getAttribute "name" (current ins) == Just "alice"

       let a = case findRight isLast ins of { Just a1 -> a1; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertRight 1" $
            getAttribute "name" (current a) == Just "camille"

       let b = case left a of { Just b'' -> b''; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertRight 2" $
            getAttribute "name" (current b) == Just "bob"

       let c = case left b of { Just c'' -> c''; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertRight 3" $
            getAttribute "name" (current c) == Just "fred"

       let d = case left c of { Just d'' -> d''; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertRight 4" $
            getAttribute "name" (current d) == Just "alice"

    -- insertRight on last child
    do let ins    = insertRight fred camille
       assertBool "insertRight lastChild" $
            getAttribute "name" (current ins) == Just "camille"

       let a = case findRight isLast ins of { Just a2 -> a2; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertRight lastChild 1" $
            getAttribute "name" (current a) == Just "fred"

    let mary = Element "employee" [("name", "mary")] []
    let new  = [fred, mary]

    -- insertManyLeft
    do let ins = insertManyLeft new camille
       assertBool "insertManyLeft leaves cursor" $
            getAttribute "name" (current ins) == Just "camille"

       let a = case left ins of { Just a3 -> a3; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyLeft 1" $
            getAttribute "name" (current a) == Just "mary"

       let b = case left a of { Just b1 -> b1; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyLeft 2" $
            getAttribute "name" (current b) == Just "fred"

       let c = case left b of { Just c1 -> c1; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyLeft 3" $
            getAttribute "name" (current c) == Just "bob"

    -- insertManyRight
    do let ins = insertManyRight new alice
       assertBool "insertManyRight leaves cursor" $
            getAttribute "name" (current ins) == Just "alice"

       let a = case right ins of { Just a4 -> a4; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyRight 1" $
            getAttribute "name" (current a) == Just "fred"

       let b = case right a of { Just b2 -> b2; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyRight 2" $
            getAttribute "name" (current b) == Just "mary"

       let c = case right b of { Just c2 -> c2; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyRight 3" $
            getAttribute "name" (current c) == Just "bob"

    -- insertFirstChild and insertLastChild
    do let ins1 = case insertFirstChild fred r of { Just ins1' -> ins1'; _ -> error "cursorInsertion: unexpected value" }
       let ins2 = case insertLastChild mary ins1 of { Just ins2' -> ins2'; _ -> error "cursorInsertion: unexpected value" }

       let a = case firstChild ins2 of { Just a5 -> a5; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insert children 1" $
            getAttribute "name" (current a) == Just "fred"

       let b = case right a of { Just b3 -> b3; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insert children 2" $
            getAttribute "name" (current b) == Just "alice"

       let c = case right b of { Just c3 -> c3; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insert children 3" $
            getAttribute "name" (current c) == Just "bob"

       let d = case right c of { Just d1 -> d1; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insert children 4" $
            getAttribute "name" (current d) == Just "camille"

       let e = case right d of { Just e' -> e'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insert children 5" $
            getAttribute "name" (current e) == Just "mary"
       assertBool "insert children 6" $ isLast e

    -- non-element insertFirstChild and insertLastChild
    do let cmt = case firstChild bob of { Just cmt' -> cmt'; _ -> error "cursorInsertion: unexpected value" }
       assertBool "non-elem insertFirstChild" $
            insertFirstChild fred cmt == Nothing
       assertBool "non-elem insertLastChild" $
            insertLastChild fred cmt == Nothing
       assertBool "non-elem insertManyFirstChild" $
            insertManyFirstChild new cmt == Nothing
       assertBool "non-elem insertManyLastChild" $
            insertManyLastChild new cmt == Nothing

    -- insertManyFirstChild
    do let ins = case insertManyFirstChild new r of { Just ins' -> ins'; _ -> error "cursorInsertion: unexpected value" }

       let a = case firstChild ins of { Just a6 -> a6; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 1" $
            getAttribute "name" (current a) == Just "fred"

       let b = case right a of { Just b4 -> b4; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 2" $
            getAttribute "name" (current b) == Just "mary"

       let c = case right b of { Just c4 -> c4; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 3" $
            getAttribute "name" (current c) == Just "alice"

       let d = case right c of { Just d2 -> d2; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 4" $
            getAttribute "name" (current d) == Just "bob"

       let e = case right d of { Just e'' -> e''; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 5" $
            getAttribute "name" (current e) == Just "camille"
       assertBool "insertManyFirstChild 6" $ isLast e


    -- insertManyLastChild
    do let ins = case insertManyLastChild new r of { Just ins'' -> ins''; _ -> error "cursorInsertion: unexpected value" }

       let a = case firstChild ins of { Just a7 -> a7; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 1" $
            getAttribute "name" (current a) == Just "alice"

       let b = case right a of { Just b5 -> b5; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 2" $
            getAttribute "name" (current b) == Just "bob"

       let c = case right b of { Just c5 -> c5; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 3" $
            getAttribute "name" (current c) == Just "camille"

       let d = case right c of { Just d3 -> d3; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 4" $
            getAttribute "name" (current d) == Just "fred"

       let e = case right d of { Just e1 -> e1; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertManyFirstChild 5" $
            getAttribute "name" (current e) == Just "mary"
       assertBool "insertManyFirstChild 6" $ isLast e

    -- insertGoLeft from middle
    do let ins    = insertGoLeft fred bob
       let a = case right ins of { Just a8 -> a8; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertGoLeft 1" $
            getAttribute "name" (current ins) == Just "fred"
       assertBool "insertGoLeft 2" $
            getAttribute "name" (current a)   == Just "bob"

    -- insertGoLeft from end
    do let ins    = insertGoLeft fred alice
       let a = case right ins of { Just a9 -> a9; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertGoLeft 3" $
            getAttribute "name" (current ins) == Just "fred"
       assertBool "insertGoLeft 4" $
            getAttribute "name" (current a)   == Just "alice"

    -- insertGoRight from middle
    do let ins    = insertGoRight fred bob
       let a = case left ins of { Just a10 -> a10; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertGoRight 1" $
            getAttribute "name" (current ins) == Just "fred"
       assertBool "insertGoRight 2" $
            getAttribute "name" (current a)   == Just "bob"

    -- insertGoRight from end
    do let ins    = insertGoRight fred camille
       let a = case left ins of { Just a11 -> a11; _ -> error "cursorInsertion: unexpected value" }
       assertBool "insertGoRight 3" $
            getAttribute "name" (current ins) == Just "fred"
       assertBool "insertGoRight 4" $
            getAttribute "name" (current a)   == Just "camille"


cursorDeletion :: Assertion
cursorDeletion = do
    let r = fromNode cursorTestTree
    let alice = case firstChild r of { Just alice' -> alice'; _ -> error "cursorDeletion: unexpected value" }
    let bob = case getChild 1 r of { Just bob' -> bob'; _ -> error "cursorDeletion: unexpected value" }
    let camille = case lastChild r of { Just camille' -> camille'; _ -> error "cursorDeletion: unexpected value" }

    -- removeLeft success
    do let (n, del) = case removeLeft bob of { Just (n',del') -> (n', del'); _ -> error "cursorDeletion: unexpected value" }
       let (b, c) = case siblings del of { [b',c'] -> (b', c'); _ -> error "cursorDeletion: unexpected value" }
       assertBool "removeLeft node1" $ getAttribute "name" n == Just "alice"
       assertBool "removeLeft node2" $ getAttribute "name" b == Just "bob"
       assertBool "removeLeft node3" $ getAttribute "name" c == Just "camille"

    -- removeLeft failure
    do assertBool "removeLeft failure" $ isNothing (removeLeft alice)

    -- removeRight success
    do let (n, del) = case removeRight bob of { Just (n'',del'') -> (n'', del''); _ -> error "cursorDeletion: unexpected value" }
       let (a, b) = case siblings del of { [a',b''] -> (a', b''); _ -> error "cursorDeletion: unexpected value" }
       assertBool "removeLeft node1" $ getAttribute "name" a == Just "alice"
       assertBool "removeLeft node2" $ getAttribute "name" b == Just "bob"
       assertBool "removeLeft node3" $ getAttribute "name" n == Just "camille"

    -- removeRight failure
    do assertBool "removeLeft failure" $ isNothing (removeRight camille)

    -- removeGoLeft success
    do let del = case removeGoLeft bob of { Just del1 -> del1; _ -> error "cursorDeletion: unexpected value" }
       let c = case right del of { Just c'' -> c''; _ -> error "cursorDeletion: unexpected value" }
       assertBool "removeGoLeft 1" $
            getAttribute "name" (current del) == Just "alice"
       assertBool "removeGoLeft 2" $
            getAttribute "name" (current c) == Just "camille"

    -- removeGoLeft failure
    do assertBool "removeGoLeft failure" $ isNothing (removeGoLeft alice)

    -- removeGoRight success
    do let del = case removeGoRight bob of { Just del2 -> del2; _ -> error "cursorDeletion: unexpected value" }
       let a = case left del of { Just a'' -> a''; _ -> error "cursorDeletion: unexpected value" }
       assertBool "removeGoRight 1" $
            getAttribute "name" (current del) == Just "camille"
       assertBool "removeGoRight 2" $
            getAttribute "name" (current a) == Just "alice"

    -- removeGoLeft failure
    do assertBool "removeGoRight failure" $ isNothing (removeGoRight camille)

    -- removeGoUp success
    do let del = case removeGoUp bob of { Just del3 -> del3; _ -> error "cursorDeletion: unexpected value" }
       let (a, c) = case childNodes (current del) of { [a1,c1] -> (a1, c1); _ -> error "cursorDeletion: unexpected value" }
       assertBool "removeGoUp 1" $ getAttribute "name" a == Just "alice"
       assertBool "removeGoUp 2" $ getAttribute "name" c == Just "camille"

    -- removeGoUp failure
    do assertBool "removeGoUp failure" $ isNothing (removeGoUp r)
