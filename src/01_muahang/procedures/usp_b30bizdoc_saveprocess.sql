CREATE OR REPLACE PROCEDURE dbo.usp_b30bizdoc_saveprocess(IN p_bizdocid character varying DEFAULT ''::character varying, IN p_rowid_docprocess character varying DEFAULT ''::character varying, IN p_branchcode character varying DEFAULT ''::character varying, IN p_doccode character varying DEFAULT ''::character varying, IN p_docdate date DEFAULT NULL::date, IN p_docno character varying DEFAULT ''::character varying, IN p_docstatus integer DEFAULT 0, IN p_issavenewdoc smallint DEFAULT 0, IN p_nuserid integer DEFAULT 0, IN p_langid integer DEFAULT 0, IN p_relationtablesxml text DEFAULT NULL::text)
 LANGUAGE plpgsql
AS $procedure$
-- =============================================
-- Coder: ThangDQ
-- Thủ tục chạy các tính năng khi lưu dữ liệu của BizDoc (BeforeCommit Save)
-- =============================================
DECLARE
	_SourceTable VARCHAR(128);
BEGIN
	-- Tự động lấy thông tin theo AppName khi thực hiện trong chương trình, không theo tham số truyền vào
	p_nUserId := dbo.ufn_sys_getvaluefromappname('UserId', p_nUserId::VARCHAR);
	
	SELECT TableHeader 
	INTO _SourceTable
	FROM dbo.B00DmCt
	WHERE Ma_Ct = p_DocCode
	LIMIT 1;

	-- Xử lý ESign check dữ liệu đã ký số không cho lưu
	IF LOWER(_SourceTable) IN ('b30bizdoc', 'b30bizdocso') THEN -- 02/04/2025 Chamvt thêm BizDocSO 
		CALL dbo.usp_ESign_CheckDataSourceTable(
			p_DocCode := p_DocCode,
			p_Stt := p_BizDocId,
			p_LangId := p_LangId
		);
	END IF;

	-- Cập nhật quy trình
	CALL dbo.usp_B20DocProcess_CreateProcess
	(
		p_Stt := p_BizDocId,
		p_RowId_DocProcess := p_RowId_DocProcess,
		p_BranchCode := p_BranchCode,
		p_DocCode := p_DocCode,
		p_DefaultDocStatus := p_DocStatus,
		p_nUserId := p_nUserId,
		p_LangId := p_LangId
	);
	
	-- Cập nhật liên kết chứng từ
	CALL dbo.usp_B30DocRelation_Update
	(
		p_RowId_SourceDoc := p_BizDocId,
		p_DocStatus := p_DocStatus::smallint,
		p_DocCode := p_DocCode,
		p_DocNo := p_DocNo,
		p_DocDate := p_DocDate,
		p_BranchCode := p_BranchCode,
		p_isSaveNewDoc := p_isSaveNewDoc,
		p_RelationTablesXML := p_RelationTablesXML,
		p_nUserId := p_nUserId,
		p_LangId := p_LangId
	);

	-- trunght dùng cho DO - Thông báo hàng về
	IF LOWER(_SourceTable) IN ('b30bizdoc') AND p_doccode='DO' THEN -- 02/04/2025 Chamvt thêm BizDocSO 
		--RAISE NOTICE 'BranchCode = %', p_branchcode;	
		CALL dbo.usp_Insert_B20Serial_From_BizDocDO
			(
			p_bizdocid := p_bizdocid,
			p_doccode := p_doccode,
			p_docdate:=p_docdate,
			p_branchcode := p_branchcode
			);
	END IF;

		
	 

END;
$procedure$
