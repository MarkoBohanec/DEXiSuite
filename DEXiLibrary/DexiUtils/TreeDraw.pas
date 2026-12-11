// TreeDraw.pas is part of
//
// DEXiLibrary, DEXi Decision Modeling Software Library
//
// Copyright (C) 2023-2026 Marko Bohanec
//
// DEXiLibrary is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// TreeDraw.pas implements three tree-drawing algorithms:
// - BottomUp: allocates space in a bottom-up way starting with each terminal node
// - Walker's algorithm: BottomUp + optimization of space between subtrees
// - QP (Quadratic-Programming): formulated and solved as a quadratic optimization problem
//
// The algorithms in this file do not render trees on any particular device,
// but rather position tree nodes to give an aesthetically pleasing rendering of the tree.
//
// For further information about the design and purpose of the algorithms, please see:
// Marko Bohanec: DEXiTree: A program for pretty drawing of trees.
//   Proc. Information Society IS 2007, Ljubljana, 8-11, 2007.
//   https://kt.ijs.si/MarkoBohanec/pub/IS2007_DEXiTree.pdf
//
// For a working implementation with examples, see https://kt.ijs.si/MarkoBohanec/dexitree.html
//
// DAG extension (2026):
// In addition to the tree structure, each node may have "secondary outputs": further output
// (upward) nodes besides its parent. Together, parents and secondary outputs represent a
// Directed Acyclic Graph (DAG). The tree structure (parents and the order of children) is
// always retained and is placed exactly as before; secondary edges are handled separately.
// Parents are always determined by the user of these classes and never changed here.
// ----------

namespace DexiUtils;

interface

 uses
  RemObjects.Elements.RTL;

type
  ETreeError = public class(Exception);

const
  STreeCannotInsertToRoot = 'Cannot insert new node "{0}" near to root';
  STreeCircularMove = 'Attempted a circular move of node "{0}"';
  STreeInvalidSecondary = 'Invalid secondary output of node "{0}"';
  STreeDuplicateOutput = 'Node "{0}" already has output "{1}"';
  STreeForeignOutput = 'Output "{1}" of node "{0}" is not part of the tree';
  STreeCycle = 'The graph contains a cycle through node "{0}"';

type
  TreeOrientation = public enum (TopDown, LeftRight, BottomUp, RightLeft);
  TreeAlignParents = public enum (Descendants, Subtree);
  TreeDrawMethod = public enum (BottomUp, Walker, QP);
  SecondaryEdgeKind = public enum (Adjacent, Upward, SameLevel, Downward);
  SecondarySide = public enum (Left, Center, Right);
  SecondaryConnectorMode = public enum (Center, Spread);

type
  TreeDrawPoint = public class
  // A point in abstract placement coordinates (the same space as TreeDrawNode.XPos and YPos).
  // Offset and YOffset are additional, unstretched displacements along the level (X) and
  // across-level (Y) directions, respectively. They allow expressing points relative to node
  // borders (e.g., YPos - Above), so that points remain correct under any XStretch/YStretch.
  // The actual (unmirrored) position is: (XStretch * X + Offset, YStretch * Y + YOffset).
  public
    constructor (aX, aY: Float; aOffset: Float := 0.0; aYOffset: Float := 0.0);
    property X: Float;
    property Y: Float;
    property Offset: Float;
    property YOffset: Float;
  end;

type
  // Internal helper classes for routing secondary edges
  TreeDrawSegment = class
  // A line segment in actual (stretched, unmirrored) coordinates
  public
    constructor (aX1, aY1, aX2, aY2: Float);
    method Crosses(aSeg: TreeDrawSegment): Boolean;
    property X1: Float;
    property Y1: Float;
    property X2: Float;
    property Y2: Float;
  end;

  TreeDrawInterval = class
  // An occupied interval along a level (a node or a vertical line), given by its left and
  // right edges, each as base (abstract X) and offset (unstretched)
  public
    constructor (aLB, aLO, aRB, aRO: Float);
    property LB: Float;
    property LO: Float;
    property RB: Float;
    property RO: Float;
  end;

  TreeDrawGapPoint = class
  // A candidate position of a secondary edge passing through a gap of some level
  public
    property XB: Float;     // abstract X
    property XO: Float;     // offset
    property DX: Float;     // actual X = XStretch * XB + XO
    property Gap: Integer;  // gap index
    property Penalty: Float;// penalty for using this gap (overcrowding)
    property Cost: Float;   // dynamic programming: best cost up to this point
    property Back: Integer; // dynamic programming: index of predecessor in previous level
  end;

  TreeDrawGapPass = class
  // A pass of a secondary edge through a gap; Points are all route points located in this gap
  public
    property Level: Integer;
    property Gap: Integer;
    property Key: Float;    // ordering key among passes through the same gap (general X direction)
    property Points: List<TreeDrawPoint>;
  end;

  TreeDrawTrack = class
  // A horizontal segment of a secondary edge in a channel, between points P1 and P2
  public
    property Channel: Integer;
    property P1: TreeDrawPoint;
    property P2: TreeDrawPoint;
    property XMin: Float;
    property XMax: Float;
    property Track: Integer;  // assigned track index
  end;

type
  TreeDrawNode = public class
  private
    fTreeDrawing: weak TreeDrawingAlgorithm;
    fOutputs: List<TreeDrawNode> := nil;  // all outputs: parent + secondary outputs; allocated lazily
    fParentIndex: Integer := -1;          // index of parent in fOutputs; -1: no parent
    fFirstChild: TreeDrawNode;
    fLastChild: TreeDrawNode;
    fNextChild: TreeDrawNode;
    fChildCount: Integer;
    fPrevChild: TreeDrawNode;
    fLeftNode: TreeDrawNode;
    fRightNode: TreeDrawNode;
    fXPos: Float;
    fXMod: Float;
    fYPos: Float;
    fIdx: Integer;
   protected
    method GetText: String; virtual;
    method GetCount: Integer; virtual;
    method GetIsTerminal: Boolean; virtual;
    method GetParent: TreeDrawNode;
    method SetParent(aParent: TreeDrawNode);
    method GetOutputCount: Integer;
    method GetOutput(aIdx: Integer): TreeDrawNode;
    method GetSecondaryCount: Integer;
    method GetSecondary(aIdx: Integer): TreeDrawNode;
    method GetHasSecondary: Boolean;
    method GetLevel: Integer;
    method GetPlacedLevel: Integer;
    method GetIndex: Integer;
    method GetItem(aIdx: Integer): TreeDrawNode;
    method GetPrevChild: TreeDrawNode;
    method GetLeftNode: TreeDrawNode;
    method GetRightNode: TreeDrawNode;
    method GetWidth: Float; virtual;
    method GetLeftWidth: Float; virtual;
    method GetRightWidth: Float; virtual;
    method GetHeight: Float; virtual;
    method GetTopHeight: Float; virtual;
    method GetBottomHeight: Float; virtual;
    method GetBefore: Float;
    method GetAfter: Float;
    method GetAbove: Float;
    method GetBelow: Float;
    method GetXPosition: Float;
    method GetYPosition: Float;
    method GetFltX: Float;
    method GetFltY: Float;
    method GetFltX0: Float;
    method GetFltY0: Float;
    method GetFltX1: Float;
    method GetFltY1: Float;
    method GetX: Integer;
    method GetY: Integer;
    method GetX0: Integer;
    method GetY0: Integer;
    method GetX1: Integer;
    method GetY1: Integer;
   public
    method DescendantOf(aNode: TreeDrawNode): Boolean;
    method AddChild(aNode: TreeDrawNode): TreeDrawNode;
    method InsertLeft(aNode: TreeDrawNode): TreeDrawNode;
    method InsertRight(aNode: TreeDrawNode): TreeDrawNode;
    method MoveToLeft(aNode: TreeDrawNode): TreeDrawNode;
    method MoveToRight(aNode: TreeDrawNode): TreeDrawNode;
    method Pull: TreeDrawNode;
    method Prune;
    method Modified;
    method IsVirtual: Boolean;
    method AddSecondary(aOutput: TreeDrawNode; aIdx: Integer := -1): Integer;
    method ClearSecondary;
    method OutputIndex(aOutput: TreeDrawNode): Integer;
    property TreeDrawing: TreeDrawingAlgorithm read fTreeDrawing write fTreeDrawing;
    property Text: String read GetText;
    property Count: Integer read GetCount;
    property IsTerminal: Boolean read GetIsTerminal;
    property Parent: TreeDrawNode read GetParent write SetParent;
    property ParentIndex: Integer read fParentIndex;
    property OutputCount: Integer read GetOutputCount;
    property Outputs[aIdx: Integer]: TreeDrawNode read GetOutput;
    property SecondaryCount: Integer read GetSecondaryCount;
    property Secondary[aIdx: Integer]: TreeDrawNode read GetSecondary;
    property HasSecondary: Boolean read GetHasSecondary;
    property Level: Integer read GetLevel;
    property PlacedLevel: Integer read GetPlacedLevel;
    property &Index: Integer read GetIndex;
    property FirstChild: TreeDrawNode read fFirstChild write fFirstChild;
    property LastChild: TreeDrawNode read fLastChild write fLastChild;
    property NextChild: TreeDrawNode read fNextChild write fNextChild;
    property PrevChild: TreeDrawNode read GetPrevChild write fPrevChild;
    property Item[aIdx: Integer]: TreeDrawNode read GetItem;
    property LeftNode: TreeDrawNode read GetLeftNode write fLeftNode;
    property RightNode: TreeDrawNode read GetRightNode write fRightNode;
    property Width: Float read GetWidth;
    property LeftWidth: Float read GetLeftWidth;
    property RightWidth: Float read GetRightWidth;
    property Height: Float read GetHeight;
    property TopHeight: Float read GetTopHeight;
    property BottomHeight: Float read GetBottomHeight;
    property Before: Float read GetBefore;
    property After: Float read GetAfter;
    property Above: Float read GetAbove;
    property Below: Float read GetBelow;
    property XPos: Float read fXPos write fXPos;
    property XMod: Float read fXMod write fXMod;
    property YPos: Float read fYPos write fYPos;
    property Idx: Integer read fIdx write fIdx;
    property XPosition: Float read GetXPosition;
    property YPosition: Float read GetYPosition;
    property FltX: Float read GetFltX;
    property FltY: Float read GetFltY;
    property FltX0: Float read GetFltX0;
    property FltY0: Float read GetFltY0;
    property FltX1: Float read GetFltX1;
    property FltY1: Float read GetFltY1;
    property X: Integer read GetX;
    property Y: Integer read GetY;
    property X0: Integer read GetX0;
    property Y0: Integer read GetY0;
    property X1: Integer read GetX1;
    property Y1: Integer read GetY1;
  end;

type
  TreeDrawSecondaryEdge = public class
  // A secondary edge from Source (input side) to Target (one of Source's secondary outputs).
  // Geometry is in abstract placement coordinates. The edge starts at Source's up border
  // (shifted by ConnectorOffset along the border) and ends at Target's down border.
  // Points contains the intermediate waypoints only; the drawing layer is expected to
  // compute the exact end points from its own anchors.
  private
    fSource: TreeDrawNode;
    fTarget: TreeDrawNode;
    fPoints: List<TreeDrawPoint>;
  public
    constructor (aSource, aTarget: TreeDrawNode);
    property Source: TreeDrawNode read fSource;
    property Target: TreeDrawNode read fTarget;
    property Kind: SecondaryEdgeKind;
    property Side: SecondarySide;
    property SourceLevel: Integer;      // level from which the edge leaves Source (tree level of Source)
    property TargetLevel: Integer;      // placed level of Target
    property ConnectorOffset: Float;    // unstretched offset along Source's up border; 0 = at the up anchor
    property TargetOffset: Float;       // reserved: offset along Target's down border
    property StartPoint: TreeDrawPoint; // approximate start: top-center of Source + ConnectorOffset
    property EndPoint: TreeDrawPoint;   // approximate end: bottom-center of Target + TargetOffset
    property Points: List<TreeDrawPoint> read fPoints;
  end;

type
  TreeDrawingAlgorithm = public class
  private
    fRoot: TreeDrawNode;
    fVirtualRoot: Boolean;
    fModifiedStructure: Boolean;
    fModifiedNodes: Boolean;
    fDrawMethod: TreeDrawMethod;
    fOrientation: TreeOrientation;
    fLevelSeparation: Float;
    fMinLevelSeparation: Float;
    fNodeSeparation: Float;
    fAlignTerminals: Boolean;
    fAlignLevels: Boolean;
    fAlignParents: TreeAlignParents;
    fLeft: Float;
    fHeight: Float;
    fLevels: Integer;
    fLevelFirst: array of TreeDrawNode;
    fLevelLast: array of TreeDrawNode;
    fXMirror: Boolean;
    fYMirror: Boolean;
    fXOffset: Float;
    fYOffset: Float;
    fXSize: Float;
    fYSize: Float;
    fWidth: Float;
    fXStretch: Float;
    fYStretch: Float;
    fHasSecondary: Boolean;
    fDrawDAG: Boolean;
    fSecondaryEdges: List<TreeDrawSecondaryEdge>;
    fCrossingWeight: Float;
    fSecondarySeparation: Float;
    fSecondaryConnectors: SecondaryConnectorMode;
    fConnectorSpacing: Float;
    fRouteAdjacent: Boolean;
  protected
    method SetCrossingWeight(aWeight: Float);
    method SetSecondarySeparation(aSeparation: Float);
    method SetSecondaryConnectors(aMode: SecondaryConnectorMode);
    method SetConnectorSpacing(aSpacing: Float);
    method SetRouteAdjacent(aRoute: Boolean);
    method GetHasSecondary: Boolean;
    method SetDrawDAG(aDrawDAG: Boolean);
    method GetSecondaryEdgeCount: Integer;
    method GetSecondaryEdge(aIdx: Integer): TreeDrawSecondaryEdge;
    method GetLevelYPos(aLev: Integer): Float;
    method MakeSecondaryEdges; virtual;
    method PlaceSecondary; virtual;
    method SetRoot(aRoot: TreeDrawNode);
    method SetDrawMethod(aMethod: TreeDrawMethod);
    method SetOrientation(aOrientation: TreeOrientation);
    method SetLevelSeparation(aSeparation: Float);
    method SetMinLevelSeparation(aSeparation: Float);
    method SetNodeSeparation(aSeparation: Float);
    method SetAlignTerminals(aAlign: Boolean);
    method SetAlignLevels(aAlign: Boolean);
    method SetAlignParents(aAlign: TreeAlignParents);
    method SetXStretch(aStretch: Float);
    method SetYStretch(aStretch: Float);
    method SetXSize(aSize: Float);
    method SetYSize(aSize: Float);
    method GetWidth: Float;
    method GetHeight: Float;
    method GetW: Integer;
    method GetH: Integer;
    method GetXS: Integer;
    method GetYS: Integer;
    method GetX0: Integer;
    method GetY0: Integer;
    method GetX1: Integer;
    method GetY1: Integer;
    method GetLevelY(aLev: Integer): Float;
    method GetLevelAbove(aLev: Integer): Float;
    method GetLevelBelow(aLev: Integer): Float;
    method GetXMirror: Boolean; virtual;
    method GetYMirror: Boolean; virtual;
    method MakeLevels;
    method Align(aNode: TreeDrawNode; aMod: Float);
    method Shift(aNode: TreeDrawNode; aMod: Float);
    method PlaceBottomUp; virtual;
    method PlaceWalker; virtual;
    method PlaceSubtrees; virtual;
    method PlaceLevels; virtual;
  public
    constructor;
    method AssureLinks;
    method AssurePlacement;
    method TransX(X: Float): Float; virtual;
    method TransY(Y: Float): Float; virtual;
    method ModifiedStructure;
    method Modified;
    method Place; virtual;
    method LevelSize(aLev: Integer; out aAbove, aBelow: Float);
    method CheckDAG(aRaise: Boolean := false): Boolean;
    property HasSecondary: Boolean read GetHasSecondary;
    property DrawDAG: Boolean read fDrawDAG write SetDrawDAG;
    property CrossingWeight: Float read fCrossingWeight write SetCrossingWeight;         // < 0: automatic (LevelSeparation)
    property SecondarySeparation: Float read fSecondarySeparation write SetSecondarySeparation; // < 0: automatic (NodeSeparation)
    property SecondaryConnectors: SecondaryConnectorMode read fSecondaryConnectors write SetSecondaryConnectors;
    property ConnectorSpacing: Float read fConnectorSpacing write SetConnectorSpacing;   // < 0: automatic (SecondarySeparation)
    property RouteAdjacent: Boolean read fRouteAdjacent write SetRouteAdjacent;           // route edges between adjacent levels
    property SecondaryEdgeCount: Integer read GetSecondaryEdgeCount;
    property SecondaryEdge[aIdx: Integer]: TreeDrawSecondaryEdge read GetSecondaryEdge;
    property LevelYPos[aLev: Integer]: Float read GetLevelYPos;
    property Root: TreeDrawNode read fRoot write SetRoot;
    property VirtualRoot: Boolean read fVirtualRoot write fVirtualRoot;
    property DrawMethod: TreeDrawMethod read fDrawMethod write SetDrawMethod;
    property Orientation: TreeOrientation read fOrientation write SetOrientation;
    property LevelSeparation: Float read fLevelSeparation write SetLevelSeparation;
    property MinLevelSeparation: Float read fMinLevelSeparation write SetMinLevelSeparation;
    property NodeSeparation: Float read fNodeSeparation write SetNodeSeparation;
    property LevelAbove[aLev: Integer]: Float read GetLevelAbove;
    property LevelBelow[aLev: Integer]: Float read GetLevelBelow;
    property LevelY[aLev: Integer]: Float read GetLevelY;
    property XMirror: Boolean read GetXMirror write fXMirror;
    property YMirror: Boolean read GetYMirror write fYMirror;
    property AlignTerminals: Boolean read fAlignTerminals write SetAlignTerminals;
    property AlignLevels: Boolean read fAlignLevels write SetAlignLevels;
    property AlignParents: TreeAlignParents read fAlignParents write SetAlignParents;
    property XOffset: Float read fXOffset write fXOffset;
    property YOffset: Float read fYOffset write fYOffset;
    property XStretch: Float read fXStretch write SetXStretch;
    property YStretch: Float read fYStretch write SetYStretch;
    property XSize: Float read fXSize write SetXSize;
    property YSize: Float read fYSize write SetYSize;
    property Levels: Integer read fLevels;
    property Width: Float read GetWidth write fWidth;
    property Height: Float read GetHeight write fHeight;
    property W: Integer read GetW;
    property H: Integer read GetH;
    property XS: Integer read GetXS;
    property YS: Integer read GetYS;
    property X0: Integer read GetX0;
    property Y0: Integer read GetY0;
    property X1: Integer read GetX1;
    property Y1: Integer read GetY1;
  end;

type
  TreeDrawingAlgorithmQP = public class (TreeDrawingAlgorithm)
  protected
    method PlaceQP; virtual;
    method PlaceSubtrees; override;
  end;

//  method OrientationToStr(o: TTreeOrientation): String;
//  method StrToOrientation(str: String): TTreeOrientation;
//  method MethodToStr(dm: TTreeDrawMethod): String;
//  method StrToMethod(str: String): TTreeDrawMethod;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

//method OrientationToStr(o: TTreeOrientation): String;
//begin
//  result := '';
//  case o of
//    TreeOrientation.TopDown:    result := 'TopDown';
//    TreeOrientation.LeftRight:  result := 'LeftRight';
//    TreeOrientation.BottomUp:   result := 'BottomUp';
//    TreeOrientation.RightLeft:  result := 'RightLeft';
//  end;
//end;
//
//method StrToOrientation(str: String): TTreeOrientation;
//begin
//  if str = 'LeftRight' then result := TreeOrientation.LeftRight
//  else if str = 'BottomUp' then result := TreeOrientation.BottomUp
//  else if str = 'RightLeft' then result := TreeOrientation.RightLeft
//  else result := TreeOrientation.TopDown;
//end;
//
//method MethodToStr(dm: TTreeDrawMethod): String;
//begin
//  result := '';
//  case dm of
//    TreeDrawMethod.BottomUp: result := 'BottomUp';
//    TreeDrawMethod.Walker:   result := 'Walker';
//    TreeDrawMethod.QP:       result := 'QP';
//  end;
//end;
//
//method StrToMethod(str: String): TTreeDrawMethod;
//begin
//  if str='BottomUp' then result := TreeDrawMethod.BottomUp
//  else if str='QP' then result := TreeDrawMethod.QP
//  else result := TreeDrawMethod.Walker;
//end;

{$REGION TreeDrawPoint, TreeDrawSecondaryEdge}

constructor TreeDrawPoint(aX, aY: Float; aOffset: Float := 0.0; aYOffset: Float := 0.0);
begin
  inherited constructor;
  X := aX;
  Y := aY;
  Offset := aOffset;
  YOffset := aYOffset;
end;

constructor TreeDrawSegment(aX1, aY1, aX2, aY2: Float);
begin
  inherited constructor;
  X1 := aX1;
  Y1 := aY1;
  X2 := aX2;
  Y2 := aY2;
end;

method TreeDrawSegment.Crosses(aSeg: TreeDrawSegment): Boolean;
// True if the two segments properly intersect (touching at end points does not count)

  method Orient(ax, ay, bx, by, cx, cy: Float): Integer;
  begin
    var d := (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
    result :=
      if d > 1.0e-9 then 1
      else if d < -1.0e-9 then -1
      else 0;
  end;

begin
  var d1 := Orient(X1, Y1, X2, Y2, aSeg.X1, aSeg.Y1);
  var d2 := Orient(X1, Y1, X2, Y2, aSeg.X2, aSeg.Y2);
  var d3 := Orient(aSeg.X1, aSeg.Y1, aSeg.X2, aSeg.Y2, X1, Y1);
  var d4 := Orient(aSeg.X1, aSeg.Y1, aSeg.X2, aSeg.Y2, X2, Y2);
  result := (d1 * d2 < 0) and (d3 * d4 < 0);
end;

constructor TreeDrawInterval(aLB, aLO, aRB, aRO: Float);
begin
  inherited constructor;
  LB := aLB;
  LO := aLO;
  RB := aRB;
  RO := aRO;
end;

constructor TreeDrawSecondaryEdge(aSource, aTarget: TreeDrawNode);
begin
  inherited constructor;
  fSource := aSource;
  fTarget := aTarget;
  fPoints := new List<TreeDrawPoint>;
  Kind := SecondaryEdgeKind.Adjacent;
  Side := SecondarySide.Center;
  SourceLevel := 0;
  TargetLevel := 0;
  ConnectorOffset := 0.0;
  TargetOffset := 0.0;
  StartPoint := nil;
  EndPoint := nil;
end;

{$ENDREGION}

{$REGION TreeDrawNode}

method TreeDrawNode.GetText: String;
begin
  result := '';
end;

method TreeDrawNode.GetCount: Integer;
begin
  result :=
    if IsTerminal then 0
    else fChildCount;
end;

method TreeDrawNode.GetIsTerminal: Boolean;
begin
  result := fChildCount = 0;
end;

method TreeDrawNode.GetParent: TreeDrawNode;
begin
  result :=
    if fParentIndex < 0 then nil
    else fOutputs[fParentIndex];
end;

method TreeDrawNode.SetParent(aParent: TreeDrawNode);
// Replaces the parent (main tree output) of this node. Secondary outputs are retained.
// If aParent is already a secondary output, it becomes the parent (no duplicate entry).
// Setting aParent to nil removes the parent entry only.
// Note: This only sets the output entry; maintaining the children lists is the
// responsibility of the caller (as in AddChild, InsertLeft, InsertRight, Pull).
begin
  if fParentIndex >= 0 then
    begin
      if fOutputs[fParentIndex] = aParent then
        exit;
      fOutputs.RemoveAt(fParentIndex);
      fParentIndex := -1;
    end;
  if aParent = nil then
    exit;
  if fOutputs = nil then
    fOutputs := new List<TreeDrawNode>;
  var lIdx := fOutputs.IndexOf(aParent);
  if lIdx < 0 then
    begin
      fOutputs.Add(aParent);
      lIdx := fOutputs.Count - 1;
    end;
  fParentIndex := lIdx;
end;

method TreeDrawNode.GetOutputCount: Integer;
begin
  result :=
    if fOutputs = nil then 0
    else fOutputs.Count;
end;

method TreeDrawNode.GetOutput(aIdx: Integer): TreeDrawNode;
require
  (aIdx >= 0) and (aIdx < OutputCount);
begin
  result := fOutputs[aIdx];
end;

method TreeDrawNode.GetSecondaryCount: Integer;
begin
  result := OutputCount;
  if fParentIndex >= 0 then
    dec(result);
end;

method TreeDrawNode.GetSecondary(aIdx: Integer): TreeDrawNode;
// aIdx is an index into secondary outputs only: 0..SecondaryCount - 1, in the order of Outputs
require
  (aIdx >= 0) and (aIdx < SecondaryCount);
begin
  if (fParentIndex >= 0) and (aIdx >= fParentIndex) then
    inc(aIdx);
  result := fOutputs[aIdx];
end;

method TreeDrawNode.GetHasSecondary: Boolean;
begin
  result := SecondaryCount > 0;
end;

method TreeDrawNode.OutputIndex(aOutput: TreeDrawNode): Integer;
begin
  result :=
    if (fOutputs = nil) or (aOutput = nil) then -1
    else fOutputs.IndexOf(aOutput);
end;

method TreeDrawNode.AddSecondary(aOutput: TreeDrawNode; aIdx: Integer := -1): Integer;
// Adds aOutput as a secondary output of this node, at position aIdx of Outputs
// (appended if aIdx < 0 or aIdx >= OutputCount). Returns the index of aOutput in Outputs.
// The parent is not affected (ParentIndex is adjusted if necessary).
// Cycles are not checked here; use TreeDrawingAlgorithm.CheckDAG for that.
begin
  if (aOutput = nil) or (aOutput = self) then
    raise new ETreeError(String.Format(STreeInvalidSecondary, Text));
  if OutputIndex(aOutput) >= 0 then
    raise new ETreeError(String.Format(STreeDuplicateOutput, Text, aOutput.Text));
  if fOutputs = nil then
    fOutputs := new List<TreeDrawNode>;
  if (aIdx < 0) or (aIdx >= fOutputs.Count) then
    begin
      fOutputs.Add(aOutput);
      result := fOutputs.Count - 1;
    end
  else
    begin
      fOutputs.Insert(aIdx, aOutput);
      if (fParentIndex >= 0) and (aIdx <= fParentIndex) then
        inc(fParentIndex);
      result := aIdx;
    end;
  if fTreeDrawing <> nil then
    fTreeDrawing.ModifiedStructure;
end;

method TreeDrawNode.ClearSecondary;
// Removes all secondary outputs; the parent is retained (and becomes Outputs[0])
begin
  if not HasSecondary then
    exit;
  var lParent := Parent;
  fOutputs.RemoveAll;
  fParentIndex := -1;
  if lParent <> nil then
    begin
      fOutputs.Add(lParent);
      fParentIndex := 0;
    end;
  if fTreeDrawing <> nil then
    fTreeDrawing.ModifiedStructure;
end;

method TreeDrawNode.GetPlacedLevel: Integer;
// Level at which the node is actually placed: the same as Level, except for
// terminal nodes when AlignTerminals is set, which are placed at the bottom level
begin
  if (fTreeDrawing <> nil) and fTreeDrawing.AlignTerminals and IsTerminal then
    begin
      fTreeDrawing.AssureLinks;
      result := fTreeDrawing.Levels - 1;
    end
  else
    result := Level;
end;

method TreeDrawNode.GetLevel: Integer;
begin
  result := 0;
  var p := Parent;
  while p <> nil do
    begin
      inc(result);
      p := p.Parent;
    end;
end;

method TreeDrawNode.GetIndex: Integer;
begin
  result := -1;
  var lIdx := -1;
  if Parent = nil then
    exit;
  var p := Parent.FirstChild;
  while p <> nil do
    begin
      inc(lIdx);
      if p = self then
        exit lIdx;
      p := p.NextChild;
    end;
end;

method TreeDrawNode.GetItem(aIdx: Integer): TreeDrawNode;
begin
  result := nil;
  if aIdx < 0 then
    exit;
  result := FirstChild;
  while result <> nil do
    begin
      if aIdx = 0 then
        exit;
      dec(aIdx);
      result := result.NextChild;
    end;
end;

method TreeDrawNode.GetPrevChild: TreeDrawNode;
begin
  fTreeDrawing.AssureLinks;
  result := fPrevChild;
end;

method TreeDrawNode.GetLeftNode: TreeDrawNode;
begin
  fTreeDrawing.AssureLinks;
  result := fLeftNode;
end;

method TreeDrawNode.GetRightNode: TreeDrawNode;
begin
  fTreeDrawing.AssureLinks;
  result := fRightNode;
end;

method TreeDrawNode.GetWidth: Float;
begin
  result := GetLeftWidth + GetRightWidth;
end;

method TreeDrawNode.GetLeftWidth: Float;
begin
  result := 0.5;
end;

method TreeDrawNode.GetRightWidth: Float;
begin
  result := 0.5;
end;

method TreeDrawNode.GetHeight: Float;
begin
  result := GetTopHeight + GetBottomHeight;
end;

method TreeDrawNode.GetTopHeight: Float;
begin
  result := 0.5;
end;

method TreeDrawNode.GetBottomHeight: Float;
begin
  result := 0.5;
end;

method TreeDrawNode.GetBefore: Float;
begin
  result := 0.0;
  case fTreeDrawing.Orientation of
    TreeOrientation.TopDown:   result := GetLeftWidth;
    TreeOrientation.LeftRight: result := GetBottomHeight;
    TreeOrientation.BottomUp:  result := GetRightWidth;
    TreeOrientation.RightLeft: result := GetTopHeight;
  end;
end;

method TreeDrawNode.GetAfter: Float;
begin
  result := 0.0;
  case fTreeDrawing.Orientation of
    TreeOrientation.TopDown:   result := GetRightWidth;
    TreeOrientation.LeftRight: result := GetTopHeight;
    TreeOrientation.BottomUp:  result := GetLeftWidth;
    TreeOrientation.RightLeft: result := GetBottomHeight;
  end;
end;

method TreeDrawNode.GetAbove: Float;
begin
  result := 0.0;
  case fTreeDrawing.Orientation of
    TreeOrientation.TopDown:   result := GetTopHeight;
    TreeOrientation.LeftRight: result := GetLeftWidth;
    TreeOrientation.BottomUp:  result := GetBottomHeight;
    TreeOrientation.RightLeft: result := GetRightWidth;
  end;
end;

method TreeDrawNode.GetBelow: Float;
begin
  result := 0.0;
  case fTreeDrawing.Orientation of
    TreeOrientation.TopDown:   result := GetBottomHeight;
    TreeOrientation.LeftRight: result := GetRightWidth;
    TreeOrientation.BottomUp:  result := GetTopHeight;
    TreeOrientation.RightLeft: result := GetLeftWidth;
  end;
end;

method TreeDrawNode.GetXPosition: Float;
begin
  fTreeDrawing.AssurePlacement;
  result := fXPos;
end;

method TreeDrawNode.GetYPosition: Float;
begin
  fTreeDrawing.AssurePlacement;
  result := fYPos;
end;

method TreeDrawNode.GetFltX: Float;
begin
  result := fTreeDrawing.TransX(XPosition);
end;

method TreeDrawNode.GetFltY: Float;
begin
  result := fTreeDrawing.TransY(YPosition);
end;

method TreeDrawNode.GetFltX0: Float;
begin
  result := fTreeDrawing.TransX(XPosition) - LeftWidth;
end;

method TreeDrawNode.GetFltY0: Float;
begin
  result := fTreeDrawing.TransY(YPosition) - TopHeight;
end;

method TreeDrawNode.GetFltX1: Float;
begin
  result := fTreeDrawing.TransX(XPosition) + RightWidth;
end;

method TreeDrawNode.GetFltY1: Float;
begin
  result := fTreeDrawing.TransY(YPosition) + BottomHeight;
end;

method TreeDrawNode.GetX: Integer;
begin
  result := Math.Round(GetFltX);
end;

method TreeDrawNode.GetY: Integer;
begin
  result := Math.Round(GetFltY);
end;

method TreeDrawNode.GetX0: Integer;
begin
  result := Math.Round(GetFltX0);
end;

method TreeDrawNode.GetY0: Integer;
begin
  result := Math.Round(GetFltY0);
end;

method TreeDrawNode.GetX1: Integer;
begin
  result := Math.Round(GetFltX1);
end;

method TreeDrawNode.GetY1: Integer;
begin
  result := Math.Round(GetFltY1);
end;

method TreeDrawNode.DescendantOf(aNode: TreeDrawNode): Boolean;
begin
  result := false;
  var p := Parent;
  while (p <> nil) and not result do
  begin
    result := p = aNode;
    p := p.Parent;
  end;
end;

method TreeDrawNode.AddChild(aNode: TreeDrawNode): TreeDrawNode;
begin
   aNode.Parent := self;
   aNode.fTreeDrawing := fTreeDrawing;
   aNode.NextChild := nil;
   if fChildCount = 0 then
     fFirstChild := aNode
   else
     fLastChild.fNextChild := aNode;
   fLastChild := aNode;
   inc(fChildCount);
   fTreeDrawing.ModifiedStructure;
   result := aNode;
end;

method TreeDrawNode.InsertLeft(aNode: TreeDrawNode): TreeDrawNode;
begin
  if Parent = nil then
    raise new ETreeError(String.Format(STreeCannotInsertToRoot, aNode.Text));
  aNode.Parent := Parent;
  aNode.fTreeDrawing := fTreeDrawing;
  aNode.fNextChild := self;
  if Parent.fFirstChild = self then
    Parent.fFirstChild := aNode
  else
    Parent.Item[&Index - 1].fNextChild := aNode;
  inc(Parent.fChildCount);
  fTreeDrawing.ModifiedStructure;
  result := aNode;
end;

method TreeDrawNode.InsertRight(aNode: TreeDrawNode): TreeDrawNode;
begin
  if Parent=nil then
    raise new ETreeError(String.Format(STreeCannotInsertToRoot, aNode.Text));
  aNode.Parent := Parent;
  aNode.fTreeDrawing := fTreeDrawing;
  aNode.fNextChild := fNextChild;
  fNextChild := aNode;
  if Parent.fLastChild = self then
    Parent.fLastChild := aNode;
  inc(Parent.fChildCount);
  fTreeDrawing.ModifiedStructure;
  result := aNode;
end;

method TreeDrawNode.MoveToLeft(aNode: TreeDrawNode): TreeDrawNode;
begin
  if DescendantOf(aNode) then
    raise new ETreeError(String.Format(STreeCircularMove, aNode.Text));
  result := InsertLeft(aNode.Pull);
end;

method TreeDrawNode.MoveToRight(aNode: TreeDrawNode): TreeDrawNode;
begin
  if DescendantOf(aNode) then
    raise new ETreeError(String.Format(STreeCircularMove, aNode.Text));
  result := InsertRight(aNode.Pull);
end;

method TreeDrawNode.Pull: TreeDrawNode;
begin
  if Parent <> nil then
    begin
      if Parent.fChildCount = 1 then
        begin
          Parent.fFirstChild := nil;
          Parent.fLastChild := nil;
        end
      else if Parent.fFirstChild = self then
        Parent.fFirstChild := fNextChild
      else
        begin
          var p := Parent.Item[&Index - 1];
          if Parent.fLastChild = self then
            Parent.fLastChild := p;
          p.fNextChild := fNextChild;
        end;
      dec(Parent.fChildCount);
      Parent := nil;
    end;
  fNextChild := nil;
  fTreeDrawing.ModifiedStructure;
  result := self;
end;

method TreeDrawNode.Prune;
begin
  fFirstChild := nil;
  fLastChild := nil;
  fChildCount := 0;
  fTreeDrawing.ModifiedStructure;
end;

method TreeDrawNode.Modified;
begin
  fTreeDrawing.Modified;
end;

method TreeDrawNode.IsVirtual: Boolean;
begin
  result := TreeDrawing.VirtualRoot and (self = TreeDrawing.Root);
end;

{$ENDREGION}

{$REGION TreeDrawingAlgorithm}

constructor TreeDrawingAlgorithm;
begin
  inherited Create;
  fVirtualRoot := false;
  fModifiedStructure := false;
  fModifiedNodes := false;
  fRoot := nil;
  fDrawMethod := TreeDrawMethod.BottomUp;
  fOrientation := TreeOrientation.TopDown;
  fLevelSeparation := 1.0;
  fMinLevelSeparation := 0.0;
  fNodeSeparation := 1.0;
  fWidth := 0.0;
  fHeight := 0.0;
  fXStretch := 1.0;
  fYStretch := 1.0;
  fXMirror := false;
  fYMirror := false;
  fAlignTerminals := false;
  fAlignLevels := false;
  fAlignParents := TreeAlignParents.Subtree;
  fLevelFirst := nil;
  fLevelLast := nil;
  fHasSecondary := false;
  fDrawDAG := false;
  fSecondaryEdges := new List<TreeDrawSecondaryEdge>;
  fCrossingWeight := -1.0;
  fSecondarySeparation := -1.0;
  fSecondaryConnectors := SecondaryConnectorMode.Center;
  fConnectorSpacing := -1.0;
  fRouteAdjacent := false;
end;

method TreeDrawingAlgorithm.SetSecondaryConnectors(aMode: SecondaryConnectorMode);
begin
  if fSecondaryConnectors <> aMode then
    Modified;
  fSecondaryConnectors := aMode;
end;

method TreeDrawingAlgorithm.SetConnectorSpacing(aSpacing: Float);
begin
  if fConnectorSpacing <> aSpacing then
    Modified;
  fConnectorSpacing := aSpacing;
end;

method TreeDrawingAlgorithm.SetRouteAdjacent(aRoute: Boolean);
begin
  if fRouteAdjacent <> aRoute then
    Modified;
  fRouteAdjacent := aRoute;
end;

method TreeDrawingAlgorithm.SetCrossingWeight(aWeight: Float);
begin
  if fCrossingWeight <> aWeight then
    Modified;
  fCrossingWeight := aWeight;
end;

method TreeDrawingAlgorithm.SetSecondarySeparation(aSeparation: Float);
begin
  if fSecondarySeparation <> aSeparation then
    Modified;
  fSecondarySeparation := aSeparation;
end;

method TreeDrawingAlgorithm.SetDrawDAG(aDrawDAG: Boolean);
begin
  if fDrawDAG <> aDrawDAG then
    Modified;
  fDrawDAG := aDrawDAG;
end;

method TreeDrawingAlgorithm.GetSecondaryEdgeCount: Integer;
begin
  AssurePlacement;
  result := fSecondaryEdges.Count;
end;

method TreeDrawingAlgorithm.GetSecondaryEdge(aIdx: Integer): TreeDrawSecondaryEdge;
begin
  AssurePlacement;
  result := fSecondaryEdges[aIdx];
end;

method TreeDrawingAlgorithm.GetLevelYPos(aLev: Integer): Float;
// Abstract (untransformed) Y position of level aLev; cf. LevelY, which is transformed and rounded
begin
  result := fLevelFirst[aLev].YPos;
end;

method TreeDrawingAlgorithm.SetRoot(aRoot: TreeDrawNode);
begin
  if fRoot = aRoot then
    exit;
  fRoot := aRoot;
  if fRoot <> nil then
    begin
      fRoot.TreeDrawing := self;
      fRoot.Parent := nil;
    end;
  ModifiedStructure;
end;

method TreeDrawingAlgorithm.SetOrientation(aOrientation: TreeOrientation);
begin
  if fOrientation <> aOrientation then
    Modified;
  fOrientation := aOrientation;
end;

method TreeDrawingAlgorithm.SetDrawMethod(aMethod: TreeDrawMethod);
begin
  if fDrawMethod <> aMethod then
    Modified;
  fDrawMethod := aMethod;
end;

method TreeDrawingAlgorithm.SetLevelSeparation(aSeparation: Float);
begin
  if fLevelSeparation <> aSeparation then
    Modified;
  fLevelSeparation := aSeparation;
end;

method TreeDrawingAlgorithm.SetMinLevelSeparation(aSeparation: Float);
begin
  if fMinLevelSeparation <> aSeparation then
    Modified;
  fMinLevelSeparation := aSeparation;
end;

method TreeDrawingAlgorithm.SetNodeSeparation(aSeparation: Float);
begin
  if fNodeSeparation <> aSeparation then
    Modified;
  fNodeSeparation := aSeparation;
end;

method TreeDrawingAlgorithm.SetAlignTerminals(aAlign: Boolean);
begin
  if fAlignTerminals <> aAlign then
    ModifiedStructure;
  fAlignTerminals := aAlign;
end;

method TreeDrawingAlgorithm.SetAlignLevels(aAlign: Boolean);
begin
  if fAlignLevels <> aAlign then
    Modified;
  fAlignLevels := aAlign;
end;

method TreeDrawingAlgorithm.SetAlignParents(aAlign: TreeAlignParents);
begin
  if fAlignParents <> aAlign then
    Modified;
  fAlignParents := aAlign;
end;

method TreeDrawingAlgorithm.SetXStretch(aStretch: Float);
begin
  fXStretch := aStretch;
  fXSize := fXStretch * fWidth;
end;

method TreeDrawingAlgorithm.SetYStretch(aStretch: Float);
begin
  fYStretch := aStretch;
  fYSize := fYStretch * fHeight;
end;

method TreeDrawingAlgorithm.SetXSize(aSize: Float);
begin
  fXSize := aSize;
  fXStretch := fXSize / fWidth;
end;

method TreeDrawingAlgorithm.SetYSize(aSize: Float);
begin
  fYSize := aSize;
  fYStretch := fYSize / fHeight;
end;

method TreeDrawingAlgorithm.MakeLevels;

  method TraverseLevel(aNode: TreeDrawNode; aLevel: Integer);
  begin
    if aLevel > fLevels then
      fLevels := aLevel;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        TraverseLevel(c, aLevel + 1);
        c := c.NextChild;
      end;
  end;

begin
  fLevels := 0;
  if Root <> nil then
    begin
      TraverseLevel(Root, 0);
      inc(fLevels);
    end;
  fLevelFirst := new TreeDrawNode[fLevels];
  fLevelLast := new TreeDrawNode[fLevels];
  for i := 0 to fLevels - 1 do
    begin
      fLevelFirst[i] := nil;
      fLevelLast[i] := nil;
    end;
end;

method TreeDrawingAlgorithm.GetHeight: Float;
begin
  AssurePlacement;
  result := fHeight;
end;

method TreeDrawingAlgorithm.GetWidth: Float;
begin
  AssurePlacement;
  result := fWidth;
end;

method TreeDrawingAlgorithm.GetW: Integer;
begin
  result := Math.Round(GetWidth + 0.5);
end;

method TreeDrawingAlgorithm.GetH: Integer;
begin
  result := Math.Round(GetHeight + 0.5);
end;

method TreeDrawingAlgorithm.GetXS: Integer;
begin
  result := Math.Round(XSize + 0.5);
end;

method TreeDrawingAlgorithm.GetYS: Integer;
begin
  result := Math.Round(YSize + 0.5);
end;

method TreeDrawingAlgorithm.GetX0: Integer;
begin
  result := Math.Round(fXOffset);
end;

method TreeDrawingAlgorithm.GetY0: Integer;
begin
  result := Math.Round(fYOffset);
end;

method TreeDrawingAlgorithm.GetX1: Integer;
begin
  result := X0 + Math.Round(fXSize);
end;

method TreeDrawingAlgorithm.GetY1: Integer;
begin
  result := Y0 + Math.Round(fYSize);
end;

method TreeDrawingAlgorithm.GetLevelAbove(aLev: Integer): Float;
begin
  var A, B: Float;
  LevelSize(aLev, out A, out B);
  result := A;
end;

method TreeDrawingAlgorithm.GetLevelBelow(aLev: Integer): Float;
begin
  var A, B: Float;
  LevelSize(aLev, out A, out B);
  result := B;
end;

method TreeDrawingAlgorithm.GetXMirror: Boolean;
begin
  result := fXMirror;
end;

method TreeDrawingAlgorithm.GetYMirror: Boolean;
begin
  result := fYMirror;
end;

method TreeDrawingAlgorithm.GetLevelY(aLev: Integer): Float;
begin
  result := fLevelFirst[aLev].Y;
end;

method TreeDrawingAlgorithm.ModifiedStructure;
begin
  fModifiedStructure := true;
end;

method TreeDrawingAlgorithm.Modified;
begin
  fModifiedNodes := true;
end;

method TreeDrawingAlgorithm.Align(aNode: TreeDrawNode; aMod: Float);
begin
  aNode.XPos := aNode.XPos + aMod;
  aMod := aMod + aNode.XMod;
  fWidth := Math.Max(fWidth, aNode.XPos + aNode.After);
  fLeft := Math.Min(fLeft, aNode.XPos - aNode.Before);
  aNode := aNode.FirstChild;
  while aNode <> nil do
    begin
      Align(aNode, aMod);
      aNode := aNode.NextChild;
    end;
end;

method TreeDrawingAlgorithm.Shift(aNode: TreeDrawNode; aMod: Float);
begin
  aNode.XPos := aNode.XPos + aMod;
  aNode := aNode.FirstChild;
  while aNode <> nil do
    begin
      Shift(aNode, aMod);
      aNode := aNode.NextChild;
    end;
end;

method TreeDrawingAlgorithm.AssureLinks;

  method AssureChildren(aNode: TreeDrawNode);
  begin
    aNode := aNode.FirstChild;
    var lPrev: TreeDrawNode := nil;
    while aNode <> nil do
      begin
        aNode.PrevChild := lPrev;
        lPrev := aNode;
        aNode := aNode.NextChild;
      end;
  end;

  method Assure(aNode: TreeDrawNode; aLev: Integer; var TermFirst, TermLast: TreeDrawNode);
  begin
    var Last: TreeDrawNode;
    if fAlignTerminals and aNode.IsTerminal then
      begin
        if TermFirst = nil then
          TermFirst := aNode;
        Last := TermLast;
      end
    else
      begin
        if fLevelFirst[aLev] = nil then
          fLevelFirst[aLev] := aNode;
        Last := fLevelLast[aLev];
      end;
    aNode.LeftNode := Last;
    if Last <> nil then
      Last.RightNode := aNode;
    aNode.RightNode := nil;
    if aNode.HasSecondary then
      fHasSecondary := true;
    if fAlignTerminals and aNode.IsTerminal then
      TermLast := aNode
    else
      fLevelLast[aLev] := aNode;
    if aNode.Parent = nil then
      aNode.PrevChild := nil
    else
      AssureChildren(aNode);
    aNode := aNode.FirstChild;
    while aNode <> nil do
      begin
        Assure(aNode, aLev + 1, var TermFirst, var TermLast);
        aNode := aNode.NextChild;
      end;
  end;

begin
  if (fRoot = nil) or not fModifiedStructure then
    exit;
  var TermFirst: TreeDrawNode := nil;
  var TermLast: TreeDrawNode := nil;
  fHasSecondary := false;
  MakeLevels;
  Assure(fRoot, 0, var TermFirst, var TermLast);
  if fAlignTerminals and (fLevelFirst.Count > 0) then
    begin
      fLevelFirst[fLevelFirst.Count - 1] := TermFirst;
      fLevelLast[fLevelLast.Count -1 ] := TermLast;
    end;
  fModifiedStructure := false;
  Modified;
end;

method TreeDrawingAlgorithm.GetHasSecondary: Boolean;
begin
  AssureLinks;
  result := (fRoot <> nil) and fHasSecondary;
end;

method TreeDrawingAlgorithm.CheckDAG(aRaise: Boolean := false): Boolean;
// Checks whether the structure rooted at Root is a valid DAG:
// (1) all outputs (parents and secondary outputs) of tree nodes are nodes of this tree, and
// (2) following outputs (upward) never leads into a cycle.
// Returns true if valid. If invalid: raises ETreeError when aRaise is set, otherwise returns false.
var
  lState: Dictionary<TreeDrawNode, Integer>; // 0: unvisited, 1: on current path, 2: done
  lNodes: List<TreeDrawNode>;
  lMessage: String;

  method Collect(aNode: TreeDrawNode);
  begin
    lState[aNode] := 0;
    lNodes.Add(aNode);
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        Collect(c);
        c := c.NextChild;
      end;
  end;

  method Visit(aNode: TreeDrawNode): Boolean;
  begin
    lState[aNode] := 1;
    for i := 0 to aNode.OutputCount - 1 do
      begin
        var lOut := aNode.Outputs[i];
        if not lState.ContainsKey(lOut) then
          begin
            lMessage := String.Format(STreeForeignOutput, aNode.Text, lOut.Text);
            exit false;
          end;
        case lState[lOut] of
          1:
            begin
              lMessage := String.Format(STreeCycle, lOut.Text);
              exit false;
            end;
          0:
            if not Visit(lOut) then
              exit false;
        end;
      end;
    lState[aNode] := 2;
    result := true;
  end;

begin
  result := true;
  if fRoot = nil then
    exit;
  lMessage := nil;
  lState := new Dictionary<TreeDrawNode, Integer>;
  lNodes := new List<TreeDrawNode>;
  Collect(fRoot);
  for each lNode in lNodes do
    if lState[lNode] = 0 then
      if not Visit(lNode) then
        begin
          result := false;
          break;
        end;
  if not result and aRaise then
    raise new ETreeError(lMessage);
end;

method TreeDrawingAlgorithm.AssurePlacement;
begin
  AssureLinks;
  if fModifiedNodes then
    Place;
  fModifiedNodes := false;
end;

method TreeDrawingAlgorithm.LevelSize(aLev: Integer; out aAbove, aBelow: Float);
begin
  aAbove := 0.0;
  aBelow := 0.0;
  var n := fLevelFirst[aLev];
  while n <> nil do
    begin
      aAbove := Math.Max(aAbove, n.Above);
      aBelow := Math.Max(aBelow, n.Below);
      n := n.RightNode;
    end;
end;

method TreeDrawingAlgorithm.PlaceLevels;

  method PlaceLevel(Y: Float; aLev: Integer);
  begin
    var n := fLevelFirst[aLev];
    while n <> nil do
      begin
        n.YPos := Y;
        n := n.RightNode;
      end;
  end;

begin
  if Levels <= 0 then
    exit;
  var A, B: Float;
  LevelSize(0, out A, out B);
  var Y := A;
  PlaceLevel(Y, 0);
  for lLev := 1 to high(fLevelFirst) do
    begin
      var Bprev := B;
      LevelSize(lLev, out A, out B);
      var Diff := fLevelSeparation;
      if fAlignLevels then
        begin
          var Sep := fLevelSeparation - Bprev - A;
          if Sep < fMinLevelSeparation then
            Diff := Diff + fMinLevelSeparation - Sep;
        end;
      if VirtualRoot and (lLev = 1) then
        // leave Y intact
      else
        Y := Y + Diff;
      PlaceLevel(Y, lLev);
    end;
  fHeight := Y + B;
end;

method TreeDrawingAlgorithm.PlaceBottomUp;
var
  X: Float;
  ReAlign: Boolean;

  method PlaceSubtrees(aNode: TreeDrawNode; out LBound, RBound: Float);
  begin
    aNode.XMod := 0.0;
    if ANode.IsTerminal then
      begin
        if X > 0.0 then
          X := X + fNodeSeparation;
        LBound := X;
        X := X + aNode.Before;
        aNode.XPos := X;
        X := X + aNode.After;
        RBound := X;
      end
    else
      begin
        var c := aNode.FirstChild;
        var L, R: Float;
        PlaceSubtrees(c, out L, out R);
        LBound := L;
        RBound := R;
        var Lc := c.XPos;
        var Rc := c.XPos;
        c := c.NextChild;
        while c <> nil do
          begin
            PlaceSubtrees(c, out L, out R);
            LBound := Math.Min(LBound, L);
            RBound := Math.Max(RBound, R);
            Rc := c.XPos;
            c := c.NextChild;
          end;
        if fAlignParents = TreeAlignParents.Descendants then
          aNode.XPos := (Lc + Rc) / 2
        else
          aNode.XPos := (LBound + RBound) / 2;
        var Ext := (aNode.Before + aNode.After) - (RBound - LBound);
        if Ext > 0.0 then
          begin
            ReAlign := true;
            X := X + Ext;
            RBound := RBound + Ext;
            Ext := Ext / 2;
            aNode.XPos := aNode.XPos + Ext;
            aNode.XMod := aNode.XMod + Ext;
          end;
      end;
  end;

begin
  if fRoot = nil then
    exit;
  X := 0.0;
  ReAlign := false;
  var LBound, RBound: Float;
  PlaceSubtrees(fRoot, out LBound, out RBound);
  fWidth := RBound - LBound;
  if ReAlign then
    begin
      fLeft := 0;
      Align(fRoot, 0);
      if fLeft < 0.0 then
        begin
          Shift(fRoot, -fLeft);
          fWidth := fWidth - fLeft;
        end;
    end;
end;

method TreeDrawingAlgorithm.PlaceWalker;

  method GetLeftmost(aNode: TreeDrawNode; aLevel, aDepth: Integer): TreeDrawNode;
  begin
    if aLevel >= aDepth then
      result := aNode
    else if aNode.IsTerminal then
      result := nil
    else
      begin
        var RNode := aNode.FirstChild;
        var LNode := GetLeftmost(RNode, aLevel + 1, aDepth);
        while (LNode = nil) and (RNode.RightNode <> nil) do
          begin
            RNode := RNode.RightNode;
            LNode := GetLeftmost(RNode, aLevel + 1, aDepth);
          end;
        result := LNode;
      end;
  end;

  method Apportion(aNode: TreeDrawNode);
  begin
    var RNode := aNode.FirstChild;
    var LNode := RNode.LeftNode;
    var CLev := 1;
    while (RNode <> nil) and (LNode <> nil) do
      begin
        var LMod := 0.0;
        var RMod := 0.0;
        var LAnc := LNode;
        var RAnc := RNode;
        for i := 1 to CLev do
          begin
            LAnc := LAnc.Parent;
            RAnc := RAnc.Parent;
            LMod := LMod + LAnc.XMod;
            RMod := RMod + RAnc.XMod;
          end;
        var Mov: Float := LNode.XPos + LMod + LNode.After + fNodeSeparation +
                   RNode.Before - (RNode.XPos + RMod);
        if Mov > 0.0 then
          begin
            var TNode := aNode;
            var CSib := 0;
            while (TNode <> nil) and (TNode <> LAnc) do
              begin
                inc(CSib);
                TNode := TNode.LeftNode;
              end;
            if TNode = nil then
              exit;
            TNode := aNode;
            var Por := Mov / CSib;
            while TNode <> LAnc do
              begin
                TNode.XPos := TNode.XPos + Mov;
                TNode.XMod := TNode.XMod + Mov;
                Mov := Mov - Por;
                TNode := TNode.LeftNode;
              end;
          end;
        inc(CLev);
        if RNode.IsTerminal then
          RNode := GetLeftmost(aNode, 0, CLev)
        else
          RNode := RNode.FirstChild;
        if RNode <> nil then
          LNode := RNode.LeftNode;
      end;
  end;

  method GetBounds(aNode: TreeDrawNode; Sum: Float; out LBound,RBound: Float);
  begin
    var X := aNode.XPos + Sum;
    if aNode.IsTerminal then
      begin
        LBound := X - aNode.Before;
        RBound := X + aNode.After;
      end
    else
      begin
        var c := aNode.FirstChild;
        while c <> nil do
          begin
            var L, R: Float;
            GetBounds(c, Sum + aNode.XMod, out L, out R);
            var Ext := ((c.Before + c.After) - (R - L)) / 2;
            if Ext > 0.0 then
              begin
                L := L - Ext;
                R := R + Ext;
              end;
            if c = aNode.FirstChild then
              begin
                LBound := L;
                RBound := R;
              end
            else
              begin
                LBound := Math.Min(LBound, L);
                RBound := Math.Max(RBound, R);
              end;
            c := c.NextChild;
          end;
      end;
  end;

  method FirstWalk(aNode: TreeDrawNode);
  begin
    aNode.XMod := 0.0;
    if aNode.IsTerminal then
      begin
        if aNode.LeftNode = nil then
          aNode.XPos := aNode.Before
        else
          with lNode := aNode.LeftNode do
            aNode.XPos := lNode.XPos + lNode.After + fNodeSeparation + aNode.Before;
      end
    else
      begin
        var c := aNode.FirstChild;
        var L := 0.0;
        var R := 0.0;
        while c <> nil do
          begin
            FirstWalk(c);
            R := c.XPos;
            if c = aNode.FirstChild then
              L := R;
            c := c.NextChild;
          end;
        if fAlignParents = TreeAlignParents.Subtree then
          GetBounds(aNode, 0.0, out L, out R); //*complex
        var M := (L + R) / 2;
        if aNode.LeftNode = nil then
          aNode.XPos := M
        else
          begin
            with lNode := aNode.LeftNode do
              aNode.XPos := lNode.XPos + lNode.After + fNodeSeparation + aNode.Before;
            aNode.XMod := aNode.XPos - M;
            Apportion(aNode);
          end;
      end;
  end;

begin
  if fRoot = nil then
    exit;
  AssureLinks;
  FirstWalk(fRoot);
  fLeft := 0;
  Align(fRoot, 0);
  if fLeft < 0.0 then
    begin
      Shift(fRoot, -fLeft);
      fWidth := fWidth - fLeft;
    end;
end;

method TreeDrawingAlgorithm.PlaceSubtrees;
begin
  if fAlignTerminals then
    PlaceBottomUp
  else if fDrawMethod = TreeDrawMethod.Walker then
    PlaceWalker
  else
    PlaceBottomUp;
end;

method TreeDrawingAlgorithm.MakeSecondaryEdges;
// Creates one TreeDrawSecondaryEdge for each secondary output of each tree node,
// in tree pre-order and, for each node, in the order of its Outputs.
// Edges from or to a virtual root are ignored.

  method Collect(aNode: TreeDrawNode);
  begin
    if not aNode.IsVirtual then
      for i := 0 to aNode.SecondaryCount - 1 do
        begin
          var lTarget := aNode.Secondary[i];
          if not lTarget.IsVirtual then
            fSecondaryEdges.Add(new TreeDrawSecondaryEdge(aNode, lTarget));
        end;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        Collect(c);
        c := c.NextChild;
      end;
  end;

begin
  fSecondaryEdges.RemoveAll;
  if fRoot <> nil then
    Collect(fRoot);
end;

method TreeDrawingAlgorithm.PlaceSecondary;
// Places all secondary edges.
//
// Geometry. Each placed level m occupies a horizontal band [top(m), bottom(m)], determined by the
// largest node extents at that level. Between bands are channels: channel k lies between levels
// k-1 and k; additionally, there is an outer channel above the first and below the last level.
// A secondary edge leaves Source at its top, i.e., in channel cs = SourceLevel, and enters Target
// at its bottom, i.e., in channel ct = TargetLevel + 1. All levels between these two channels
// are passed, each through one gap between neighboring nodes (or left/right of all nodes):
//   cs = ct: Adjacent edge: no levels to pass; a straight line, or, if RouteAdjacent is set,
//            a "Z" path along a horizontal track in channel cs;
//   cs > ct: Upward edge: passes levels cs-1 down to ct; all segments are straight;
//   cs < ct: SameLevel or Downward edge: passes levels cs up to ct-1; the first and the last
//            channel are traversed with a "U-turn" along a horizontal track in that channel.
//
// Connectors. In Spread mode, edges leaving a node are classified as Left or Right of the
// node's parent line, depending on their general direction, and their connectors are spread
// along the node's up border accordingly (e.g., -12-*--3-).
//
// Choosing gaps. For each edge, the sequence of gaps is chosen by dynamic programming, minimizing
// total length + CrossingWeight * (number of crossings with tree lines and previously placed
// secondary edges + penalties for overcrowded gaps). Edges are placed in order of increasing
// number of passed levels. Occupied intervals at each level are node extents and vertical lines
// of aligned terminals.
//
// Avoiding overlaps. After routing, edges that pass through the same gap are distributed evenly
// across the gap (ordered by their general direction), and horizontal segments that overlap in
// the same channel are assigned to different horizontal tracks.
//
// Coordinates. Routing is carried out in actual (stretched, unmirrored) coordinates; resulting
// points are stored as TreeDrawPoints (abstract position + unstretched offsets). If secondary edges
// extend beyond the tree, the whole drawing is shifted and Width/Height are extended.
//
// Note: Called from within Place, so only fields (XPos, YPos) may be used here,
// not XPosition/YPosition, which would recursively invoke AssurePlacement.
var
  sx, sy: Float;                                // stretch factors
  lFirst, lLast: Integer;                       // first and last level containing drawn nodes
  lMargin: Float;                               // half of the minimum distance between edges and nodes
  lWeight: Float;                               // cost of one crossing
  lOuter: Float;                                // height of outer channels
  lInf: Float;
  lLevY, lLevA, lLevB: array of Float;          // per level: abstract Y, max above, max below
  lChanY0, lChanY1: array of Float;             // per channel (index k - lFirst): actual Y range
  lChanSegs: array of List<TreeDrawSegment>;    // per channel (index k - lFirst): obstacle segments
  lIntervals: array of List<TreeDrawInterval>;  // per level: occupied intervals, left to right
  lGapUse: array of List<Integer>;             // per level and gap: number of edges passing
  lPasses: List<TreeDrawGapPass>;               // all passes of edges through gaps
  lTracks: List<TreeDrawTrack>;                 // all horizontal segments in channels

  method DevX(aBase, aOffset: Float): Float;
  begin
    result := sx * aBase + aOffset;
  end;

  method DevY(aBase, aOffset: Float): Float;
  begin
    result := sy * aBase + aOffset;
  end;

  method BandTop(aLev: Integer): Float;
  begin
    result := DevY(lLevY[aLev], -lLevA[aLev]);
  end;

  method BandBottom(aLev: Integer): Float;
  begin
    result := DevY(lLevY[aLev], lLevB[aLev]);
  end;

  method ChanPos(k: Integer; aFrac: Float; out aBase, aOffset: Float);
  // Y position in channel k at fraction aFrac (0 = upper edge, 1 = lower edge), as base and offset
  begin
    if k <= lFirst then
      begin
        aBase := lLevY[lFirst];
        aOffset := -lLevA[lFirst] - lOuter * (1 - aFrac);
      end
    else if k > lLast then
      begin
        aBase := lLevY[lLast];
        aOffset := lLevB[lLast] + lOuter * aFrac;
      end
    else
      begin
        aBase := (1 - aFrac) * lLevY[k - 1] + aFrac * lLevY[k];
        aOffset := (1 - aFrac) * lLevB[k - 1] - aFrac * lLevA[k];
      end;
  end;

  method ChanMid(k: Integer): Float;  // actual Y of the middle of channel k
  begin
    var lB, lO: Float;
    ChanPos(k, 0.5, out lB, out lO);
    result := DevY(lB, lO);
  end;

  method NewChanPoint(aXB, aXO: Float; k: Integer): TreeDrawPoint;  // point in the middle of channel k
  begin
    var lB, lO: Float;
    ChanPos(k, 0.5, out lB, out lO);
    result := new TreeDrawPoint(aXB, lB, aXO, lO);
  end;

  method AddSegment(aSeg: TreeDrawSegment);
  // Adds aSeg as an obstacle to all channels it overlaps
  begin
    var lMin := Math.Min(aSeg.Y1, aSeg.Y2);
    var lMax := Math.Max(aSeg.Y1, aSeg.Y2);
    for k := lFirst to lLast + 1 do
      if (lMin < lChanY1[k - lFirst]) and (lMax > lChanY0[k - lFirst]) then
        lChanSegs[k - lFirst].Add(aSeg);
  end;

  method SegCost(aX1, aY1, aX2, aY2: Float; k: Integer): Float;
  // Cost of a straight segment in channel k: length + weighted number of crossings
  begin
    var lSeg := new TreeDrawSegment(aX1, aY1, aX2, aY2);
    var lCrossings := 0;
    for each lObs in lChanSegs[k - lFirst] do
      if lSeg.Crosses(lObs) then
        inc(lCrossings);
    result := Math.Sqrt((aX2 - aX1) * (aX2 - aX1) + (aY2 - aY1) * (aY2 - aY1)) + lWeight * lCrossings;
  end;

  method UTurnCost(aX1, aY1, aX2, aY2: Float; k: Integer): Float;
  // Cost of path (aX1, aY1) -> (aX1, yc) -> (aX2, yc) -> (aX2, aY2), where yc is the middle of channel k
  begin
    var yc := ChanMid(k);
    result := SegCost(aX1, aY1, aX1, yc, k) + SegCost(aX1, yc, aX2, yc, k) + SegCost(aX2, yc, aX2, aY2, k);
  end;

  method IntCenter(aInt: TreeDrawInterval): Float;
  begin
    result := (DevX(aInt.LB, aInt.LO) + DevX(aInt.RB, aInt.RO)) / 2;
  end;

  method InsertInterval(aLev: Integer; aInt: TreeDrawInterval);
  // Inserts aInt into the list of aLev, keeping it ordered from left to right
  begin
    var lList := lIntervals[aLev];
    var lCenter := IntCenter(aInt);
    var lPos := lList.Count;
    while (lPos > 0) and (IntCenter(lList[lPos - 1]) > lCenter) do
      dec(lPos);
    lList.Insert(lPos, aInt);
  end;

  method PrepareTree(aNode: TreeDrawNode);
  // Collects tree lines as obstacle segments, and node extents and vertical tree lines
  // (of terminals aligned to the bottom level) as occupied intervals
  begin
    if not aNode.IsVirtual then
      begin
        var lLev := aNode.PlacedLevel;
        InsertInterval(lLev, new TreeDrawInterval(aNode.XPos, -aNode.Before, aNode.XPos, aNode.After));
        var lParent := aNode.Parent;
        if (lParent <> nil) and not lParent.IsVirtual then
          begin
            var lX := DevX(aNode.XPos, 0.0);
            var lY := DevY(aNode.YPos, -aNode.Above);
            var lPX := DevX(lParent.XPos, 0.0);
            var lPY := DevY(lParent.YPos, lParent.Below);
            if lLev <> aNode.Level then
              begin // terminal aligned to the bottom level: vertical line up to its tree level
                var lLY := DevY(lLevY[aNode.Level], 0.0);
                AddSegment(new TreeDrawSegment(lX, lY, lX, lLY));
                for m := aNode.Level to lLev - 1 do
                  InsertInterval(m, new TreeDrawInterval(aNode.XPos, 0.0, aNode.XPos, 0.0));
                lY := lLY;
              end;
            AddSegment(new TreeDrawSegment(lX, lY, lPX, lPY));
          end;
      end;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        PrepareTree(c);
        c := c.NextChild;
      end;
  end;

  method GapEdges(aLev, aGap: Integer; out aL, aR: Float): Boolean;
  // Actual X of the left and right edge of gap aGap of level aLev; returns false if the gap is
  // closed (no space between the neighboring intervals). Outer gaps are open to one side (+/-lInf).
  begin
    var lList := lIntervals[aLev];
    var lCount := lList.Count;
    aL := -lInf;
    aR := lInf;
    if aGap > 0 then
      aL := DevX(lList[aGap - 1].RB, lList[aGap - 1].RO);
    if aGap < lCount then
      aR := DevX(lList[aGap].LB, lList[aGap].LO);
    result := aR - aL > 0.0;
  end;

  method GapCoords(aLev, aGap: Integer; aX: Float; out aXB, aXO: Float);
  // Converts actual X position aX within gap aGap of level aLev into base and offset,
  // relative to the gap's edges (so that the position remains within the gap under any stretch)
  begin
    var lList := lIntervals[aLev];
    var lCount := lList.Count;
    if lCount = 0 then
      begin
        aXB := 0.0;
        aXO := aX;
      end
    else if aGap = 0 then
      begin
        var lInt := lList[0];
        aXB := lInt.LB;
        aXO := lInt.LO - (DevX(lInt.LB, lInt.LO) - aX);
      end
    else if aGap = lCount then
      begin
        var lInt := lList[lCount - 1];
        aXB := lInt.RB;
        aXO := lInt.RO + (aX - DevX(lInt.RB, lInt.RO));
      end
    else
      begin
        var lIntL := lList[aGap - 1];
        var lIntR := lList[aGap];
        var lL := DevX(lIntL.RB, lIntL.RO);
        var lR := DevX(lIntR.LB, lIntR.LO);
        var t := if lR - lL > 0.0 then (aX - lL) / (lR - lL) else 0.5;
        aXB := (1 - t) * lIntL.RB + t * lIntR.LB;
        aXO := (1 - t) * lIntL.RO + t * lIntR.LO;
      end;
  end;

  method GapPoint(aLev, aGap: Integer; aIdeal: Float): TreeDrawGapPoint;
  // Candidate position in gap aGap (0..Count) of level aLev, as close as possible to aIdeal (actual X);
  // gap 0 is left of all intervals, gap Count right of them. Returns nil if the gap is closed.
  begin
    var lL, lR: Float;
    if not GapEdges(aLev, aGap, out lL, out lR) then
      exit nil;
    var lLo := lL + lMargin;
    var lHi := lR - lMargin;
    var lX :=
      if lLo > lHi then (lL + lR) / 2
      else Math.Max(lLo, Math.Min(lHi, aIdeal));
    result := new TreeDrawGapPoint;
    result.Gap := aGap;
    result.DX := lX;
    var lXB, lXO: Float;
    GapCoords(aLev, aGap, lX, out lXB, out lXO);
    result.XB := lXB;
    result.XO := lXO;
    result.Cost := lInf;
    result.Back := -1;
    // penalty for an overcrowded gap: an additional edge would get less than 2 * lMargin of space
    var lUse := lGapUse[aLev][aGap];
    result.Penalty :=
      if (lUse > 0) and ((lR - lL) / (lUse + 2) < 2 * lMargin) then lWeight
      else 0.0;
  end;

  method PassCount(aEdge: TreeDrawSecondaryEdge): Integer;
  begin
    result := Math.Abs(aEdge.SourceLevel - (aEdge.TargetLevel + 1));
  end;

  method AddRouteSegments(aEdge: TreeDrawSecondaryEdge; aFrom: Integer; aSX, aSY, aEX, aEY: Float);
  // Adds the route of aEdge, starting at (aSX, aSY), through Points[aFrom..], to (aEX, aEY), as obstacles
  begin
    var lPX := aSX;
    var lPY := aSY;
    for i := aFrom to aEdge.Points.Count - 1 do
      begin
        var lP := aEdge.Points[i];
        var lQX := DevX(lP.X, lP.Offset);
        var lQY := DevY(lP.Y, lP.YOffset);
        AddSegment(new TreeDrawSegment(lPX, lPY, lQX, lQY));
        lPX := lQX;
        lPY := lQY;
      end;
    AddSegment(new TreeDrawSegment(lPX, lPY, aEX, aEY));
  end;

  method AddTrack(k: Integer; aP1, aP2: TreeDrawPoint);
  begin
    var lTrack := new TreeDrawTrack;
    lTrack.Channel := k;
    lTrack.P1 := aP1;
    lTrack.P2 := aP2;
    lTracks.Add(lTrack);
  end;

  method RouteEdge(aEdge: TreeDrawSecondaryEdge);
  begin
    var lSource := aEdge.Source;
    var lTarget := aEdge.Target;
    var cs := aEdge.SourceLevel;
    var ct := aEdge.TargetLevel + 1;

    // start point: the last existing waypoint (aligned terminal), otherwise top of Source
    var lSB := lSource.XPos;
    var lSO := aEdge.ConnectorOffset;
    var lSX := DevX(lSB, lSO);
    var lSY: Float;
    if aEdge.Points.Count > 0 then
      begin
        var lP := aEdge.Points[aEdge.Points.Count - 1];
        lSY := DevY(lP.Y, lP.YOffset);
      end
    else
      lSY := DevY(lSource.YPos, -lSource.Above);
    // end point: bottom of Target
    var lEB := lTarget.XPos;
    var lEO := aEdge.TargetOffset;
    var lEX := DevX(lEB, lEO);
    var lEY := DevY(lTarget.YPos, lTarget.Below);
    var lFirstNew := aEdge.Points.Count;

    // levels to pass
    var lUp := cs > ct;
    var lLevels := new List<Integer>;
    if lUp then
      begin
        for m := cs - 1 downto ct do
          lLevels.Add(m);
      end
    else
      begin
        for m := cs to ct - 1 do
          lLevels.Add(m);
      end;
    var n := lLevels.Count;
    if n = 0 then
      begin // adjacent
        if fRouteAdjacent then
          begin // Z path along a track in channel cs
            var lP1 := NewChanPoint(lSB, lSO, cs);
            var lP2 := NewChanPoint(lEB, lEO, cs);
            aEdge.Points.Add(lP1);
            aEdge.Points.Add(lP2);
            AddTrack(cs, lP1, lP2);
          end;
        AddRouteSegments(aEdge, lFirstNew, lSX, lSY, lEX, lEY);
        exit;
      end;

    // candidate gap points for each passed level
    var lCand := new List<List<TreeDrawGapPoint>>;
    for i := 0 to n - 1 do
      begin
        var lm := lLevels[i];
        var lIdeal := lSX + (lEX - lSX) * (i + 1) / (n + 1);
        var lList := new List<TreeDrawGapPoint>;
        for g := 0 to lIntervals[lm].Count do
          lList.Add(GapPoint(lm, g, lIdeal));
        lCand.Add(lList);
      end;

    // dynamic programming: first passed level
    var m0 := lLevels[0];
    for each lPt in lCand[0] do
      if lPt <> nil then
        lPt.Cost := lPt.Penalty +
          (if lUp then SegCost(lSX, lSY, lPt.DX, BandBottom(m0), cs)
           else UTurnCost(lSX, lSY, lPt.DX, BandTop(m0), cs));

    // dynamic programming: further levels
    for i := 1 to n - 1 do
      begin
        var mp := lLevels[i - 1];
        var mc := lLevels[i];
        var k := if lUp then mp else mc;   // channel between levels mp and mc
        var yFrom := if lUp then BandTop(mp) else BandBottom(mp);
        var yTo := if lUp then BandBottom(mc) else BandTop(mc);
        for each lPt in lCand[i] do
          if lPt <> nil then
            for j := 0 to lCand[i - 1].Count - 1 do
              begin
                var lPrev := lCand[i - 1][j];
                if (lPrev = nil) or (lPrev.Cost >= lInf) then
                  continue;
                var lCost := lPrev.Cost + lPt.Penalty + SegCost(lPrev.DX, yFrom, lPt.DX, yTo, k);
                if lCost < lPt.Cost then
                  begin
                    lPt.Cost := lCost;
                    lPt.Back := j;
                  end;
              end;
      end;

    // dynamic programming: last passed level -> Target
    var mn := lLevels[n - 1];
    var yLast := if lUp then BandTop(mn) else BandBottom(mn);
    var lBest := -1;
    var lBestCost := lInf;
    for j := 0 to lCand[n - 1].Count - 1 do
      begin
        var lPt := lCand[n - 1][j];
        if (lPt = nil) or (lPt.Cost >= lInf) then
          continue;
        var lCost := lPt.Cost +
          (if lUp then SegCost(lPt.DX, yLast, lEX, lEY, ct)
           else UTurnCost(lPt.DX, yLast, lEX, lEY, ct));
        if lCost < lBestCost then
          begin
            lBestCost := lCost;
            lBest := j;
          end;
      end;
    if lBest < 0 then
      begin // no route found (should not happen): straight line
        AddRouteSegments(aEdge, lFirstNew, lSX, lSY, lEX, lEY);
        exit;
      end;

    // backtracking
    var lChosen := new TreeDrawGapPoint[n];
    var lIdx := lBest;
    for i := n - 1 downto 0 do
      begin
        lChosen[i] := lCand[i][lIdx];
        lIdx := lChosen[i].Back;
      end;

    // waypoints, passes and tracks
    var lUStart: TreeDrawPoint := nil;
    if not lUp then
      begin
        lUStart := NewChanPoint(lSB, lSO, cs);
        aEdge.Points.Add(lUStart);
      end;
    for i := 0 to n - 1 do
      begin
        var lm := lLevels[i];
        var lPt := lChosen[i];
        var lPass := new TreeDrawGapPass;
        lPass.Level := lm;
        lPass.Gap := lPt.Gap;
        lPass.Key := ((if i = 0 then lSX else lChosen[i - 1].DX) + (if i = n - 1 then lEX else lChosen[i + 1].DX)) / 2;
        lPass.Points := new List<TreeDrawPoint>;
        if lUp then
          begin
            lPass.Points.Add(new TreeDrawPoint(lPt.XB, lLevY[lm], lPt.XO, lLevB[lm]));
            lPass.Points.Add(new TreeDrawPoint(lPt.XB, lLevY[lm], lPt.XO, -lLevA[lm]));
          end
        else
          begin
            if i = 0 then
              begin
                var lU := NewChanPoint(lPt.XB, lPt.XO, cs);
                lPass.Points.Add(lU);
                AddTrack(cs, lUStart, lU);
              end;
            lPass.Points.Add(new TreeDrawPoint(lPt.XB, lLevY[lm], lPt.XO, -lLevA[lm]));
            lPass.Points.Add(new TreeDrawPoint(lPt.XB, lLevY[lm], lPt.XO, lLevB[lm]));
            if i = n - 1 then
              lPass.Points.Add(NewChanPoint(lPt.XB, lPt.XO, ct));
          end;
        for each lP in lPass.Points do
          aEdge.Points.Add(lP);
        lPasses.Add(lPass);
        lGapUse[lm][lPt.Gap] := lGapUse[lm][lPt.Gap] + 1;
      end;
    if not lUp then
      begin
        var lUEnd := NewChanPoint(lEB, lEO, ct);
        AddTrack(ct, aEdge.Points[aEdge.Points.Count - 1], lUEnd);
        aEdge.Points.Add(lUEnd);
      end;

    // the new route becomes an obstacle for subsequent edges
    AddRouteSegments(aEdge, lFirstNew, lSX, lSY, lEX, lEY);
  end;

  method VerticalStart(aEdge: TreeDrawSecondaryEdge): Boolean;
  // True if aEdge leaves Source vertically (U-turn or Z path); such edges overlap if not spread
  begin
    result :=
      (aEdge.Kind = SecondaryEdgeKind.SameLevel) or (aEdge.Kind = SecondaryEdgeKind.Downward) or
      ((aEdge.Kind = SecondaryEdgeKind.Adjacent) and fRouteAdjacent);
  end;

  method SpreadOffsets(aNode: TreeDrawNode; aEdges: List<TreeDrawSecondaryEdge>; aLeans: List<Float>;
    aRefLean: Float; aTarget: Boolean);
  // Spreads the ends of aEdges along aNode's border: edges whose lean (horizontal displacement
  // per level) is smaller than aRefLean go to the left, others to the right. Within each side,
  // ends are ordered by lean, so that the edges do not cross each other near the node; the most
  // outward-leaning edge gets the outermost position. Sets ConnectorOffset and Side (aTarget = false)
  // or TargetOffset (aTarget = true).
  begin
    var lLeft := new List<TreeDrawSecondaryEdge>;
    var lRight := new List<TreeDrawSecondaryEdge>;
    var lLeftLeans := new List<Float>;
    var lRightLeans := new List<Float>;
    for i := 0 to aEdges.Count - 1 do
      begin
        var lLean := aLeans[i];
        var lList := if lLean < aRefLean then lLeft else lRight;
        var lLeanList := if lLean < aRefLean then lLeftLeans else lRightLeans;
        var lPos := lLeanList.Count;
        while (lPos > 0) and (lLeanList[lPos - 1] > lLean) do
          dec(lPos);
        lList.Insert(lPos, aEdges[i]);
        lLeanList.Insert(lPos, lLean);
      end;
    var lSpacing := if fConnectorSpacing < 0.0 then 2 * lMargin else fConnectorSpacing;
    // left: the leftmost-leaning edge gets the outermost position
    var lStep := lSpacing;
    if lLeft.Count * lStep > 0.8 * aNode.Before then
      lStep := 0.8 * aNode.Before / lLeft.Count;
    for i := 0 to lLeft.Count - 1 do
      begin
        var lOffset := -(lLeft.Count - i) * lStep;
        if aTarget then
          lLeft[i].TargetOffset := lOffset
        else
          begin
            lLeft[i].Side := SecondarySide.Left;
            lLeft[i].ConnectorOffset := lOffset;
          end;
      end;
    // right: the rightmost-leaning edge gets the outermost position
    lStep := lSpacing;
    if lRight.Count * lStep > 0.8 * aNode.After then
      lStep := 0.8 * aNode.After / lRight.Count;
    for i := 0 to lRight.Count - 1 do
      begin
        var lOffset := (i + 1) * lStep;
        if aTarget then
          lRight[i].TargetOffset := lOffset
        else
          begin
            lRight[i].Side := SecondarySide.Right;
            lRight[i].ConnectorOffset := lOffset;
          end;
      end;
  end;

  method EdgeLean(aEdge: TreeDrawSecondaryEdge; aFromTarget: Boolean): Float;
  // Horizontal displacement per level of aEdge, seen from Source (or from Target if aFromTarget)
  begin
    var lSpan := Math.Max(1, Math.Abs(aEdge.SourceLevel - aEdge.TargetLevel));
    var lDX := DevX(aEdge.Target.XPos, 0.0) - DevX(aEdge.Source.XPos, 0.0);
    result := (if aFromTarget then -lDX else lDX) / lSpan;
  end;

  method SpreadConnectors(aSource: TreeDrawNode; aEdges: List<TreeDrawSecondaryEdge>);
  // Assigns sides and connector offsets to edges leaving aSource. In Spread mode, all edges are
  // spread relative to the parent line. In Center mode, only edges leaving vertically are spread
  // (relative to the vertical), and only if there are at least two of them.
  begin
    var lEdges := new List<TreeDrawSecondaryEdge>;
    var lLeans := new List<Float>;
    var lRefLean := 0.0;
    if fSecondaryConnectors = SecondaryConnectorMode.Spread then
      begin
        var lParent := aSource.Parent;
        if (lParent <> nil) and not lParent.IsVirtual then
          lRefLean := DevX(lParent.XPos, 0.0) - DevX(aSource.XPos, 0.0);
        for each lEdge in aEdges do
          begin
            lEdges.Add(lEdge);
            lLeans.Add(EdgeLean(lEdge, false));
          end;
      end
    else
      begin
        for each lEdge in aEdges do
          if VerticalStart(lEdge) then
            begin
              lEdges.Add(lEdge);
              lLeans.Add(EdgeLean(lEdge, false));
            end;
        if lEdges.Count < 2 then
          exit;
      end;
    SpreadOffsets(aSource, lEdges, lLeans, lRefLean, false);
  end;

  method SpreadTargets;
  // Spreads the ends of edges that enter the same Target vertically (U-turn or Z path),
  // if there are at least two of them
  begin
    var lTargets := new List<TreeDrawNode>;
    var lGroups := new Dictionary<TreeDrawNode, List<TreeDrawSecondaryEdge>>;
    for each lEdge in fSecondaryEdges do
      if VerticalStart(lEdge) then // same condition holds for the vertical end
        begin
          if not lGroups.ContainsKey(lEdge.Target) then
            begin
              lGroups.Add(lEdge.Target, new List<TreeDrawSecondaryEdge>);
              lTargets.Add(lEdge.Target);
            end;
          lGroups[lEdge.Target].Add(lEdge);
        end;
    for each lTarget in lTargets do
      begin
        var lEdges := lGroups[lTarget];
        if lEdges.Count < 2 then
          continue;
        var lLeans := new List<Float>;
        for each lEdge in lEdges do
          lLeans.Add(EdgeLean(lEdge, true));
        SpreadOffsets(lTarget, lEdges, lLeans, 0.0, true);
      end;
  end;

  method DistributeGaps;
  // Distributes edges that pass through the same gap evenly across the gap, ordered by Key
  begin
    for m := lFirst to lLast do
      for g := 0 to lIntervals[m].Count do
        begin
          if lGapUse[m][g] < 2 then
            continue;
          // collect passes through this gap, ordered by Key
          var lList := new List<TreeDrawGapPass>;
          for each lPass in lPasses do
            if (lPass.Level = m) and (lPass.Gap = g) then
              begin
                var lPos := lList.Count;
                while (lPos > 0) and (lList[lPos - 1].Key > lPass.Key) do
                  dec(lPos);
                lList.Insert(lPos, lPass);
              end;
          var lCount := lList.Count;
          var lL, lR: Float;
          GapEdges(m, g, out lL, out lR);
          for i := 0 to lCount - 1 do
            begin
              var lX: Float :=
                if (lL > -lInf) and (lR < lInf) then lL + (lR - lL) * (i + 1) / (lCount + 1)
                else if lR < lInf then lR - lMargin - (lCount - 1 - i) * 2 * lMargin  // outer left gap
                else lL + lMargin + i * 2 * lMargin;                                   // outer right gap
              var lXB, lXO: Float;
              GapCoords(m, g, lX, out lXB, out lXO);
              for each lP in lList[i].Points do
                begin
                  lP.X := lXB;
                  lP.Offset := lXO;
                end;
            end;
        end;
  end;

  method AssignTracks;
  // Assigns overlapping horizontal segments in the same channel to different tracks
  begin
    for k := lFirst to lLast + 1 do
      begin
        // collect this channel's horizontal segments, ordered by their left end
        var lList := new List<TreeDrawTrack>;
        for each lTrack in lTracks do
          if lTrack.Channel = k then
            begin
              var lX1 := DevX(lTrack.P1.X, lTrack.P1.Offset);
              var lX2 := DevX(lTrack.P2.X, lTrack.P2.Offset);
              lTrack.XMin := Math.Min(lX1, lX2);
              lTrack.XMax := Math.Max(lX1, lX2);
              var lPos := lList.Count;
              while (lPos > 0) and (lList[lPos - 1].XMin > lTrack.XMin) do
                dec(lPos);
              lList.Insert(lPos, lTrack);
            end;
        if lList.Count = 0 then
          continue;
        // greedy interval coloring
        var lEnds := new List<Float>;
        for each lTrack in lList do
          begin
            var t := 0;
            while (t < lEnds.Count) and (lEnds[t] + 2 * lMargin > lTrack.XMin) do
              inc(t);
            if t = lEnds.Count then
              lEnds.Add(lTrack.XMax)
            else
              lEnds[t] := lTrack.XMax;
            lTrack.Track := t;
          end;
        // position tracks evenly across the channel
        var lCount := lEnds.Count;
        for each lTrack in lList do
          begin
            var lB, lO: Float;
            ChanPos(k, (lTrack.Track + 1.0) / (lCount + 1.0), out lB, out lO); // note: Integer / Integer would be integer division
            lTrack.P1.Y := lB;
            lTrack.P1.YOffset := lO;
            lTrack.P2.Y := lB;
            lTrack.P2.YOffset := lO;
          end;
      end;
  end;

  method ShiftY(aNode: TreeDrawNode; aMod: Float);
  begin
    aNode.YPos := aNode.YPos + aMod;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        ShiftY(c, aMod);
        c := c.NextChild;
      end;
  end;

begin
  MakeSecondaryEdges;

  // routing setup
  sx := if fXStretch > 0.0 then fXStretch else 1.0;
  sy := if fYStretch > 0.0 then fYStretch else 1.0;
  lInf := 1.0e300;
  lFirst := if VirtualRoot then 1 else 0;
  lLast := Levels - 1;
  lMargin := (if fSecondarySeparation < 0.0 then fNodeSeparation * sx else fSecondarySeparation) / 2;
  lWeight := if fCrossingWeight < 0.0 then fLevelSeparation * sy else fCrossingWeight;
  lOuter := Math.Max(fMinLevelSeparation, fLevelSeparation / 4) * sy;

  // classification
  for each lEdge in fSecondaryEdges do
    begin
      var lSource := lEdge.Source;
      var lTarget := lEdge.Target;
      lEdge.Side := SecondarySide.Center;
      lEdge.ConnectorOffset := 0.0;
      lEdge.TargetOffset := 0.0;
      lEdge.Points.RemoveAll;
      // An edge leaves Source at its tree level (relevant for terminals aligned to the bottom level)
      lEdge.SourceLevel := lSource.Level;
      lEdge.TargetLevel := lTarget.PlacedLevel;
      var lSpan := lEdge.SourceLevel - lEdge.TargetLevel;
      lEdge.Kind :=
        if lSpan = 1 then SecondaryEdgeKind.Adjacent
        else if lSpan > 1 then SecondaryEdgeKind.Upward
        else if lSpan = 0 then SecondaryEdgeKind.SameLevel
        else SecondaryEdgeKind.Downward;
    end;

  // connectors (edges of the same source are consecutive in fSecondaryEdges) and target ends
  var lGroup := new List<TreeDrawSecondaryEdge>;
  for i := 0 to fSecondaryEdges.Count - 1 do
    begin
      lGroup.Add(fSecondaryEdges[i]);
      if (i = fSecondaryEdges.Count - 1) or (fSecondaryEdges[i + 1].Source <> fSecondaryEdges[i].Source) then
        begin
          SpreadConnectors(fSecondaryEdges[i].Source, lGroup);
          lGroup := new List<TreeDrawSecondaryEdge>;
        end;
    end;
  SpreadTargets;

  // terminals aligned to the bottom level: the edge first runs along the Source's tree line
  // up to its tree level (as in tree drawing)
  for each lEdge in fSecondaryEdges do
    if lEdge.Source.PlacedLevel <> lEdge.Source.Level then
      lEdge.Points.Add(new TreeDrawPoint(lEdge.Source.XPos, GetLevelYPos(lEdge.Source.Level), lEdge.ConnectorOffset, 0.0));

  if (fSecondaryEdges.Count > 0) and (lLast >= lFirst) then
    begin
      // levels
      lLevY := new Float[Levels];
      lLevA := new Float[Levels];
      lLevB := new Float[Levels];
      for m := lFirst to lLast do
        begin
          var lAbove, lBelow: Float;
          LevelSize(m, out lAbove, out lBelow);
          lLevY[m] := GetLevelYPos(m);
          lLevA[m] := lAbove;
          lLevB[m] := lBelow;
        end;

      // channels
      var lChanCount := lLast + 2 - lFirst;
      lChanY0 := new Float[lChanCount];
      lChanY1 := new Float[lChanCount];
      lChanSegs := new List<TreeDrawSegment>[lChanCount];
      for k := lFirst to lLast + 1 do
        begin
          var ki := k - lFirst;
          lChanSegs[ki] := new List<TreeDrawSegment>;
          if k = lFirst then
            begin
              lChanY1[ki] := BandTop(lFirst);
              lChanY0[ki] := lChanY1[ki] - lOuter;
            end
          else if k = lLast + 1 then
            begin
              lChanY0[ki] := BandBottom(lLast);
              lChanY1[ki] := lChanY0[ki] + lOuter;
            end
          else
            begin
              lChanY0[ki] := BandBottom(k - 1);
              lChanY1[ki] := BandTop(k);
            end;
        end;

      // occupied intervals and tree lines
      lIntervals := new List<TreeDrawInterval>[Levels];
      for m := 0 to Levels - 1 do
        lIntervals[m] := new List<TreeDrawInterval>;
      PrepareTree(fRoot);
      lGapUse := new List<Integer>[Levels];
      for m := 0 to Levels - 1 do
        begin
          lGapUse[m] := new List<Integer>;
          for g := 0 to lIntervals[m].Count do
            lGapUse[m].Add(0);
        end;
      lPasses := new List<TreeDrawGapPass>;
      lTracks := new List<TreeDrawTrack>;

      // routing, in order of increasing number of passed levels
      var lOrder := new List<TreeDrawSecondaryEdge>;
      for each lEdge in fSecondaryEdges do
        begin
          var lPass := PassCount(lEdge);
          var lPos := lOrder.Count;
          while (lPos > 0) and (PassCount(lOrder[lPos - 1]) > lPass) do
            dec(lPos);
          lOrder.Insert(lPos, lEdge);
        end;
      for each lEdge in lOrder do
        RouteEdge(lEdge);

      // avoiding overlaps
      DistributeGaps;
      AssignTracks;

      // extend the drawing if necessary
      var lMinX := lInf;
      var lMaxX := -lInf;
      var lMinY := lInf;
      var lMaxY := -lInf;
      for each lEdge in fSecondaryEdges do
        for each lP in lEdge.Points do
          begin
            var lX := DevX(lP.X, lP.Offset);
            var lY := DevY(lP.Y, lP.YOffset);
            lMinX := Math.Min(lMinX, lX);
            lMaxX := Math.Max(lMaxX, lX);
            lMinY := Math.Min(lMinY, lY);
            lMaxY := Math.Max(lMaxY, lY);
          end;
      if lMinX < lInf then
        begin
          if lMinX < 0.0 then
            begin
              var d := (lMargin - lMinX) / sx;
              Shift(fRoot, d);
              for each lEdge in fSecondaryEdges do
                for each lP in lEdge.Points do
                  lP.X := lP.X + d;
              fWidth := fWidth + d;
              lMaxX := lMaxX + d * sx;
            end;
          fWidth := Math.Max(fWidth, (lMaxX + lMargin) / sx);
          if lMinY < 0.0 then
            begin
              var d := (lMargin - lMinY) / sy;
              ShiftY(fRoot, d);
              for each lEdge in fSecondaryEdges do
                for each lP in lEdge.Points do
                  lP.Y := lP.Y + d;
              fHeight := fHeight + d;
              lMaxY := lMaxY + d * sy;
            end;
          fHeight := Math.Max(fHeight, (lMaxY + lMargin) / sy);
        end;
    end;

  // approximate end points (after any shifting)
  for each lEdge in fSecondaryEdges do
    begin
      var lSource := lEdge.Source;
      var lTarget := lEdge.Target;
      lEdge.StartPoint := new TreeDrawPoint(lSource.XPos, lSource.YPos, lEdge.ConnectorOffset, -lSource.Above);
      lEdge.EndPoint := new TreeDrawPoint(lTarget.XPos, lTarget.YPos, lEdge.TargetOffset, lTarget.Below);
    end;
end;

method TreeDrawingAlgorithm.Place;
begin
  AssureLinks;
  fWidth := 0.0;
  fHeight := 0;
  PlaceLevels;
  PlaceSubtrees;
  fSecondaryEdges.RemoveAll;
  if fDrawDAG and HasSecondary then
    PlaceSecondary;
  SetXStretch(fXStretch);
  SetYStretch(fYStretch);
end;

method TreeDrawingAlgorithm.TransX(X: Float): Float;
begin
  if XMirror then X := fWidth - X;
  result := fXStretch * X + fXOffset;
end;

method TreeDrawingAlgorithm.TransY(Y: Float): Float;
begin
  if YMirror then Y := fHeight - Y;
  result := fYStretch * Y + fYOffset;
end;

{$ENDREGION}

{$REGION TreeDrawingAlgorithmQP}

method TreeDrawingAlgorithmQP.PlaceQP;
var
  n, me, mi, q: Integer;
  G, CI, CE: QPMatrix;
  g0, ci0, ce0, x, u: FltArray;
  a: IntArray;
  f: Float;

  method AsEquality(aNode: TreeDrawNode): Boolean;
  begin
    result :=
      aNode.IsTerminal and
      (aNode.NextChild <> nil) and
      aNode.NextChild.IsTerminal and
      (aNode.Parent = aNode.NextChild.Parent);
  end;

  method GetDim(aNode: TreeDrawNode);
  begin
    aNode.Idx := n;
    inc(n);
    if aNode.RightNode <> nil then
      if AsEquality(aNode) then
        inc(me)
      else
        inc(mi);
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        GetDim(c);
        c := c.NextChild;
      end;
  end;

  method Formulate(aNode: TreeDrawNode);
  begin
    if aNode.Idx >= 0 then
      begin
        G[aNode.Idx, aNode.Idx] := 2.0 * (1 + aNode.Count);
        if (aNode.Parent <> nil) and (aNode.Parent.Idx >= 0) then
          begin
            G[aNode.Idx, aNode.Parent.Idx] := -2;
            G[aNode.Parent.Idx, aNode.Idx] := -2;
          end;
      end;
    if aNode.RightNode <> nil then
      if AsEquality(aNode) then
        begin
          CE[aNode.Idx, me] := -1;
          CE[aNode.RightNode.Idx, me] := 1;
          ce0[me] := -(aNode.After + NodeSeparation + aNode.RightNode.Before);
          inc(me);
        end
      else
        begin
          CI[aNode.Idx, mi] := -1;
          CI[aNode.RightNode.Idx, mi] := 1;
          ci0[mi] := -(aNode.After + NodeSeparation + aNode.RightNode.Before);
          inc(mi);
        end;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        Formulate(c);
        c := c.NextChild;
      end;
  end;

  method GetBounds(aNode: TreeDrawNode; var LBound, RBound: Float);
  begin
    var xx :=
      if aNode.Idx >= 0 then x[aNode.Idx]
      else 0;
    LBound := Math.Min(LBound, xx - aNode.Before);
    RBound := Math.Max(RBound, xx + aNode.After);
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        GetBounds(c, var LBound, var RBound);
        c := c.NextChild;
    end;
  end;

  method SetPos(aNode: TreeDrawNode);
  begin
    if aNode.Idx >= 0 then
      aNode.XPos := x[aNode.Idx] + Root.XPos;
    var c := aNode.FirstChild;
    while c <> nil do
      begin
        SetPos(c);
        c := c.NextChild;
      end;
  end;

begin
  n := -1;
  me := 0;
  mi := 0;
  GetDim(Root);
  if n = 0 then
    begin
      Root.XPos := 0;
      x := new Float[0];
    end
  else
    begin
      G := DualQP.QPMatrix(n, n);   DualQP.ZeroMatrix(G);  g0 := Utils.NewFltArray(n);
      CE := DualQP.QPMatrix(n, me); DualQP.ZeroMatrix(CE); ce0 := Utils.NewFltArray(me);
      CI := DualQP.QPMatrix(n, mi); DualQP.ZeroMatrix(CI); ci0 := Utils.NewFltArray(mi);
      me := 0;
      mi := 0;
      Formulate(Root);
      DualQP.DualOpt(G, CI, CE, g0, ci0, ce0, out f, out x, out u, out a, out q);
    end;
  var LBound := 0.0;
  var RBound := 0.0;
  GetBounds(Root, var LBound, var RBound);
  Root.XPos := -LBound;
  x := Utils.ConcatenateFltArrays(x, [Root.XPos]);
  Width := RBound + Root.XPos;
  SetPos(Root);
end;

method TreeDrawingAlgorithmQP.PlaceSubtrees;
begin
  if AlignTerminals then
    PlaceBottomUp
  else if DrawMethod = TreeDrawMethod.QP then
    PlaceQP
  else
    inherited PlaceSubtrees;
end;

{$ENDREGION}

end.
