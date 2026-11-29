<root>
	<navigator>
		<LinkCommand>
			<Items>
				<Item_0>
					<Caption>
						<Vietnamese>Lấy chi tiết Đơn đặt hàng mua</Vietnamese>
						<English>Import order's detail</English>
						<Chinese>进口订单的细节</Chinese>
						<Japanese>インポート順の詳細</Japanese>
						<Korean>수입 주문의 세부 모습입니다.</Korean>
					</Caption>
					<Execute>
						<Eval_ConvertFromB30BizDocDetailPO_GetData />
					</Execute>
				</Item_0>
				<Item_1>
					<Caption>
						<Vietnamese>Lấy chi tiết Yêu cầu trả hàng</Vietnamese>
						<English>Import order's detail</English>
						<Chinese>进口订单的细节</Chinese>
						<Japanese>インポート順の詳細</Japanese>
						<Korean>수입 주문의 세부 모습입니다.</Korean>
					</Caption>
					<Execute>
						<Eval_ConvertFromBizDocRR_Detail_GetData />
					</Execute>
				</Item_1>
			</Items>
		</LinkCommand>
	</navigator>
	<panelEditor>
		<Dock>Fill</Dock>
		<Rows>
			<Row_0>
				<SizeType>AutoSize</SizeType>
			</Row_0>
			<Row_1>
				<SizeType>Percent</SizeType>
				<Height>100</Height>
			</Row_1>
			<Row_2>
				<SizeType>AutoSize</SizeType>
			</Row_2>
		</Rows>
		<Cols>
			<Column_0>
				<SizeType>Percent</SizeType>
				<Width>100</Width>
			</Column_0>
		</Cols>
		<Controls>
			<panelParent>
				<Row>0</Row>
				<Column>0</Column>
				<Cols>
					<Column_1>
						<SizeType>Percent</SizeType>
						<Width>52</Width>
					</Column_1>
					<Column_2>
						<SizeType>Absolute</SizeType>
						<Width>10</Width>
					</Column_2>
					<Column_3>
						<SizeType>Percent</SizeType>
						<Width>48</Width>
					</Column_3>
				</Cols>
				<Controls>
					<lblDocDate>
						<Text>
							<Vietnamese>Ngày</Vietnamese>
							<English>Date</English>
							<Chinese>日期</Chinese>
							<Japanese>日付</Japanese>
							<Korean>날짜.</Korean>
						</Text>
						<Row />
						<Column>0</Column>
					</lblDocDate>
					<panelDocDate>
						<Column>1</Column>
						<ColumnSpan>3</ColumnSpan>
						<Cols>
							<Column_0>
								<SizeType>Absolute</SizeType>
								<Width>100</Width>
							</Column_0>
							<Column_2>
								<SizeType>Absolute</SizeType>
								<Width>110</Width>
							</Column_2>
							<Column_6>
								<SizeType>Percent</SizeType>
								<Width>1</Width>
							</Column_6>
						</Cols>
						<Controls>
							<txtDocDate>
								<ClassName>BravoDateInputBox</ClassName>
								<DataMember>DocDate</DataMember>
								<Column>0</Column>
								<Row />
								<Anchor>Top,Left,Right</Anchor>
							</txtDocDate>
							<lblDocNo>
								<Text>
									<Vietnamese>Số lệnh</Vietnamese>
									<English>No.</English>
									<Chinese>数</Chinese>
									<Japanese>数</Japanese>
									<Korean>번호.</Korean>
								</Text>
								<Column>1</Column>
							</lblDocNo>
							<txtDocNo>
								<ClassName>BravoTextBox</ClassName>
								<CharacterCasing>Upper</CharacterCasing>
								<DataMember>DocNo</DataMember>
								<Column>2</Column>
							</txtDocNo>
							<lblCurrencyCode>
								<Text>
									<Vietnamese>Tiền tệ</Vietnamese>
									<English>Currency</English>
									<Chinese>货币</Chinese>
									<Japanese>通貨</Japanese>
									<Korean>통화.</Korean>
								</Text>
								<Column>3</Column>
							</lblCurrencyCode>
							<lookupCurrencyCode>
								<bindingMembers>
									<ExchangeRateOperator>ExchangeRateOperator</ExchangeRateOperator>
									<DecimalRound>DecimalRound</DecimalRound>
									<Id>Id_Currency</Id>
								</bindingMembers>
								<ClassName>BravoLookupBox</ClassName>
								<DataMember>CurrencyCode</DataMember>
								<zDisplayTextFormat>{0}</zDisplayTextFormat>
								<SelectKey>IsGroup=False</SelectKey>
								<LookupKey>Currency</LookupKey>
								<Width>68</Width>
								<Column>4</Column>
							</lookupCurrencyCode>
							<lookupDocStatus>
								<bindingMembers>
									<IsCancelled>IsCancelled</IsCancelled>
									<Lock>Lock</Lock>
									<PostGL>PostGL</PostGL>
								</bindingMembers>
								<ClassName>BravoLookupBox</ClassName>
								<DataMember>DocStatus</DataMember>
								<LookupKey>DocStatus</LookupKey>
								<FilterKey>Ma_Nvu IS NULL OR Ma_Nvu='{=Ma_Nvu}'</FilterKey>
								<ReadOnly>True</ReadOnly>
								<TabStop>False</TabStop>
								<BorderStyle>None</BorderStyle>
								<Style>BackColor:240,240,240;</Style>
								<fontStyle>Bold</fontStyle>
								<TextAlign>Right</TextAlign>
								<Column>6</Column>
								<Anchor>Top,Right,Bottom,Left</Anchor>
								<AutoSize>True</AutoSize>
							</lookupDocStatus>
						</Controls>
						<AutoSize>True</AutoSize>
					</panelDocDate>
					<lblCustomerId>
						<Text>
							<Vietnamese>Nhà cung cấp</Vietnamese>
							<English>Vendor</English>
							<Chinese>供应商</Chinese>
							<Japanese>ベンダー</Japanese>
							<Korean>공급 업체</Korean>
							<French>lblCustomerId</French>
						</Text>
						<Row />
						<Column>0</Column>
						<Anchor>Top,Bottom,Left,Right</Anchor>
					</lblCustomerId>
					<lookupCustomerId>
						<bindingMembers>
							<Address>Address</Address>
							<Person>ContactPerson</Person>
						</bindingMembers>
						<Anchor>Left,Right</Anchor>
						<ClassName>BravoLookupBox</ClassName>
						<DataMember>CustomerId</DataMember>
						<LookupKey>Customer</LookupKey>
						<SelectKey>IsGroup=False</SelectKey>
						<Column>1</Column>
					</lookupCustomerId>
					<lblAddress>
						<Text>
							<Vietnamese>Địa chỉ</Vietnamese>
							<English>Address</English>
							<Chinese>地址</Chinese>
							<Japanese>アドレス</Japanese>
							<Korean>주소.</Korean>
							<French>lblAddress</French>
						</Text>
						<Row />
						<Column>0</Column>
					</lblAddress>
					<txtAddress>
						<ClassName>BravoTextBox</ClassName>
						<DataMember>Address</DataMember>
						<Column>1</Column>
						<Anchor>Left,Right</Anchor>
					</txtAddress>
					<lblContactPerson>
						<Text>
							<Vietnamese>Người đại diện</Vietnamese>
							<English>Represented by</English>
							<Chinese>表示为</Chinese>
							<Japanese>代表される</Japanese>
							<Korean>의해 대표가 되어 있다.</Korean>
							<French>lblContactPerson</French>
						</Text>
						<Row />
						<Column>0</Column>
					</lblContactPerson>
					<txtContactPerson>
						<ClassName>BravoTextBox</ClassName>
						<DataMember>ContactPerson</DataMember>
						<Column>1</Column>
						<Anchor>Left,Right</Anchor>
					</txtContactPerson>
					<lblClassify>
						<Text>
							<Vietnamese>Phân loại</Vietnamese>
							<English>Classify</English>
							<Chinese>分类</Chinese>
							<Japanese>分類する</Japanese>
							<Korean>분류하다</Korean>
						</Text>
						<Row />
						<Column>0</Column>
					</lblClassify>
					<lookupClassify>
						<DataMember>Classify</DataMember>
						<ClassName>BravoLookupBox</ClassName>
						<LookupKey>Class</LookupKey>
						<FilterKey>ParentCode='Classify' </FilterKey>
						<Column>1</Column>
						<Anchor>15</Anchor>
						<Doc>Fill</Doc>
					</lookupClassify>
					<lblTransCode>
						<Text>
							<Vietnamese>Giao dịch</Vietnamese>
							<English>Transaction</English>
							<Chinese>交易</Chinese>
							<Japanese>トランザクション</Japanese>
							<Korean>거래.</Korean>
							<French>lblTransCode</French>
						</Text>
						<Row />
						<Column>0</Column>
					</lblTransCode>
					<lookupTransCode>
						<ClassName>BravoLookupBox</ClassName>
						<DataMember>TransCode</DataMember>
						<LookupKey>Trans</LookupKey>
						<FilterKey>ISNULL(TransTypeCode,'{=TransTypeCode}')='{=TransTypeCode}' AND {=BranchFilter('BranchCode')}</FilterKey>
						<Column>1</Column>
						<Anchor>Left,Right</Anchor>
					</lookupTransCode>
					<panelHeaderRight>
						<AutoSize>True</AutoSize>
						<Anchor>Top,Bottom,Left,Right</Anchor>
						<Row>1</Row>
						<Column>3</Column>
						<RowSpan>5</RowSpan>
						<Cols>
							<Column_1>
								<SizeType>Percent</SizeType>
								<Width>100</Width>
							</Column_1>
						</Cols>
						<Controls>
							<lblHandoverDate>
								<Text>
									<Vietnamese>Dự kiến hàng về</Vietnamese>
									<English>Handover date</English>
									<Japanese>配信の時間</Japanese>
									<Chinese>交货时间</Chinese>
									<Korean>배달 시간</Korean>
								</Text>
								<Row />
								<Column>0</Column>
							</lblHandoverDate>
							<HandoverDate>
								<ClassName>BravoDateInputBox</ClassName>
								<DataMember>HandoverDate</DataMember>
								<Column>1</Column>
								<Anchor>15</Anchor>
							</HandoverDate>
							<lblWarehouseId>
								<Text>
									<Vietnamese>Kho nhập</Vietnamese>
									<English>Receiving warehouse</English>
									<Chinese>运送到</Chinese>
									<Japanese>出荷する</Japanese>
									<Korean>배.</Korean>
									<French>lblWarehouseId</French>
								</Text>
								<Row />
								<Column>0</Column>
							</lblWarehouseId>
							<txtWarehouseId>
								<ClassName>BravoLookupBox</ClassName>
								<LookupKey>Warehouse</LookupKey>
								<DataMember>WarehouseId</DataMember>
								<SelectKey>IsGroup=False</SelectKey>
								<Column>1</Column>
								<Anchor>15</Anchor>
							</txtWarehouseId>
							<lblEmployeeId2>
								<Text>
									<Vietnamese>Người nhận</Vietnamese>
									<English>Receiver</English>
									<Chinese>运送到</Chinese>
									<Japanese>出荷する</Japanese>
									<Korean>배.</Korean>
									<French>lblReceiverCode</French>
								</Text>
								<Row />
								<Column>0</Column>
							</lblEmployeeId2>
							<txtEmployeeId2>
								<ClassName>BravoLookupBox</ClassName>
								<LookupKey>Employee</LookupKey>
								<DataMember>EmployeeId2</DataMember>
								<SelectKey>IsGroup=False</SelectKey>
								<Column>1</Column>
								<Anchor>15</Anchor>
							</txtEmployeeId2>
							<lblEmployeeId>
								<Text>
									<Vietnamese>Nhân viên</Vietnamese>
									<English>Employee</English>
									<Chinese>员工</Chinese>
									<Japanese>スタッフ</Japanese>
									<Korean>직원들.</Korean>
									<French>lblEmployeeId</French>
								</Text>
								<Row />
								<Column>0</Column>
							</lblEmployeeId>
							<EmployeeId>
								<ClassName>BravoLookupBox</ClassName>
								<DataMember>EmployeeId</DataMember>
								<LookupKey>Employee</LookupKey>
								<SelectKey>IsGroup=False</SelectKey>
								<Column>1</Column>
								<Anchor>Left,Right</Anchor>
							</EmployeeId>
							<lblDeptId>
								<Text>
									<Vietnamese>Bộ phận</Vietnamese>
									<English>Department</English>
									<Japanese>部門名</Japanese>
									<Chinese>部门名称</Chinese>
									<Korean>부서 이름</Korean>
								</Text>
								<Row />
								<Column>0</Column>
							</lblDeptId>
							<txtDeptId>
								<ClassName>BravoLookupBox</ClassName>
								<DataMember>DeptId</DataMember>
								<LookupKey>Dept</LookupKey>
								<SelectKey>IsGroup=False</SelectKey>
								<Column>1</Column>
								<Anchor>15</Anchor>
							</txtDeptId>
						</Controls>
					</panelHeaderRight>
				</Controls>
				<AutoSize>True</AutoSize>
				<Margin>5,5,5,2</Margin>
			</panelParent>
			<splitMain>
				<Row>1</Row>
				<Column>0</Column>
				<ClassName>BravoSplitContainer</ClassName>
				<Anchor>Top, Bottom, Left, Right</Anchor>
				<Orientation>Horizontal</Orientation>
				<SplitterDistance>500</SplitterDistance>
				<Panel1>
					<Controls>
						<BravoGridContainer1>
							<Row />
							<Column>0</Column>
							<Assembly>Bravo.DataEditor</Assembly>
							<ClassName>BravoGridContainer</ClassName>
							<Items>
								<Item_Detail>
									<DataMember>vB30BizDocDetail_Edit</DataMember>
									<DeleteRowEvent>
										<Execute>
											<Eval_TotalOriginalAmount0 />
											<Eval_TotalAmount0 />
											<Eval_TotalOriginalAmount3 />
											<Eval_TotalAmount3 />
											<Eval_TotalOriginalAmount />
											<Eval_TotalAmount />
										</Execute>
									</DeleteRowEvent>
									<Cols>
										<ItemId>
											<Editor>
												<bindingMembers>
													<Name>Name_Item</Name>
													<Unit>Unit_Item</Unit>
												</bindingMembers>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>Item</LookupKey>
												<SelectKey>IsGroup=False</SelectKey>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>100</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mã hàng</Vietnamese>
														<English>Item</English>
														<Chinese>项目</Chinese>
														<Japanese>アイテム</Japanese>
														<Korean>항목.</Korean>
													</Text>
												</Row_0>
											</Rows>
										</ItemId>
										<ItemName>
											<Editor>
												<Expr>!Empty(ItemId)</Expr>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>250</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Tên vật tư, hàng hóa</Vietnamese>
														<English>Item name</English>
														<Japanese>項目名</Japanese>
														<Chinese>项目名称</Chinese>
														<Korean>상품명</Korean>
													</Text>
												</Row_0>
											</Rows>
										</ItemName>
										<Unit>
											<Editor>
												<bindingMembers>
													<ConvertRate>ConvertRate9</ConvertRate>
												</bindingMembers>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>ItemUnit</LookupKey>
												<FilterKey>ItemId={=ISNULL(ItemId,0)}</FilterKey>
												<Expr>!Empty(ItemId)</Expr>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>60</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đvt</Vietnamese>
														<English>Unit</English>
														<Chinese>单位</Chinese>
														<Japanese>ユニット</Japanese>
														<Korean>단위</Korean>
													</Text>
												</Row_0>
											</Rows>
										</Unit>
										<EstimatedTimeDelivery>
											<Editor>
												<ClassName>BravoDateInputBox</ClassName>
											</Editor>
											<Width>110</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Dự kiến giao hàng</Vietnamese>
														<English>E.T.D</English>
														<Chinese>预产期</Chinese>
														<Japanese>出産予定</Japanese>
														<Korean>배달 예측.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</EstimatedTimeDelivery>
										<IsPromotionItem>
											<Style>BackColor:LightYellow;DataType:System.Boolean;ImageAlign:CenterCenter;</Style>
											<Width>70</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Là hàng khuyến mãi</Vietnamese>
														<English>Is promotion item</English>
														<Japanese>販促品ですか</Japanese>
														<Chinese>属于促销商品</Chinese>
														<Korean>홍보용 상품인가요</Korean>
													</Text>
												</Row_0>
											</Rows>
										</IsPromotionItem>
										<Quantity9>
											<Editor>
												<ClassName>BravoQuantityInputBox</ClassName>
											</Editor>
											<Width>80</Width>
											<Style>TextAlign:RightTop;Format:"Q";</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Số lượng</Vietnamese>
														<English>Quantity</English>
														<Chinese>数量</Chinese>
														<Japanese>数量</Japanese>
														<Korean>양이냐.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</Quantity9>
										<convertrate9>
											<Visible>False</Visible>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Hệ số quy đổi</Vietnamese>
													</Text>
												</Row_0>
											</Rows>
											<Width>80</Width>
										</convertrate9>
										<quantity>
											<Visible>False</Visible>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Số lượng (đvt chuẩn)</Vietnamese>
													</Text>
												</Row_0>
											</Rows>
											<Width>80</Width>
										</quantity>
										<PurchaseUnitPrice>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
											</Editor>
											<Width>100</Width>
											<Style>TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đơn giá hóa đơn mua</Vietnamese>
														<English>Purchase unit price</English>
														<Chinese>采购单价</Chinese>
														<Japanese>購入単価}</Japanese>
														<Korean>구매 단가</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</PurchaseUnitPrice>
										<TimeDiscount>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
											</Editor>
											<Width>80</Width>
											<Style>TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Giảm giá thời điểm</Vietnamese>
														<English>Time discount</English>
														<Chinese>时间折扣</Chinese>
														<Japanese>時間割引}</Japanese>
														<Korean>시간 할인</Korean>
													</Text>
												</Row_0>
											</Rows>
										</TimeDiscount>
										<InvoiceUnitPrice>
											<Width>100</Width>
											<Style>TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đơn giá xuất hóa đơn</Vietnamese>
														<English>Invoice unit price</English>
														<Chinese>发票单价</Chinese>
														<Japanese>請求単価}</Japanese>
														<Korean>청구 단가</Korean>
													</Text>
												</Row_0>
											</Rows>
										</InvoiceUnitPrice>
										<OriginalUnitCost>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
											</Editor>
											<Width>100</Width>
											<Style>TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đơn giá {=CurrencyCode}</Vietnamese>
														<English>Unit cost {=CurrencyCode}</English>
														<Chinese>价格{=CurrencyCode}</Chinese>
														<Japanese>価格{=CurrencyCode}</Japanese>
														<Korean>가격은{=CurrencyCode}.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</OriginalUnitCost>
										<OriginalAmount9>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
											</Editor>
											<Width>110</Width>
											<Style>TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Thành tiền {=CurrencyCode}</Vietnamese>
														<English>Amount {=CurrencyCode}</English>
														<Chinese>量的{=CurrencyCode}</Chinese>
														<Japanese>量{=CurrencyCode}</Japanese>
														<Korean>건설활 동량{=CurrencyCode}.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</OriginalAmount9>
										<Amount9>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
												<Expr>!Empty(OriginalAmount9)</Expr>
											</Editor>
											<Width>110</Width>
											<Style>Format:"C";TextAlign:RightTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Thành tiền {=CONFIG('M_Ma_Tte0')}</Vietnamese>
														<English>{=CONFIG('M_Ma_Tte0')} Amount</English>
														<Chinese>{=CONFIG('M_Ma_Tte0')}金额</Chinese>
														<Japanese>{=CONFIG('M_Ma_Tte0')}額</Japanese>
														<Korean>{=CONFIG('M_Ma_Tte0')}에 따른.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</Amount9>
										<TaxCode>
											<Editor>
												<bindingMembers>
													<Rate>TaxRate</Rate>
													<Type>TaxType</Type>
													<PriceIncludeTax>PriceIncludeTax</PriceIncludeTax>
												</bindingMembers>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>Tax</LookupKey>
												<SelectKey>IsGroup=False AND Type=1</SelectKey>
											</Editor>
											<Style>BackColor:LavenderBlush;TextAlign:LeftTop;</Style>
											<Width>45</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Thuế</Vietnamese>
														<English>VAT</English>
														<Chinese>增值税</Chinese>
														<Japanese>付加価値税（VAT）</Japanese>
														<Korean>부가 가치세.</Korean>
														<French />
													</Text>
													<Style>TextAlign:CenterCenter;</Style>
												</Row_0>
											</Rows>
										</TaxCode>
										<TaxRate>
											<Style>BackColor:LavenderBlush;Format:"P0";TextAlign:RightTop;</Style>
											<Width>45</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>%VAT</Vietnamese>
														<English>%VAT</English>
														<Chinese>增值税％</Chinese>
														<Japanese>％の付加価値税</Japanese>
														<Korean>%의 부가 가치세.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</TaxRate>
										<OriginalAmount3>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
												<Expr>!Empty(TaxCode)</Expr>
											</Editor>
											<Style>BackColor:LavenderBlush;TextAlign:RightTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Tiền thuế {=CurrencyCode}</Vietnamese>
														<English>VAT amount {=CurrencyCode}</English>
														<Chinese>增值税额{=CurrencyCode}</Chinese>
														<Japanese>付加価値税の額{=CurrencyCode}</Japanese>
														<Korean>부가 가치세 금액{=CurrencyCode}.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</OriginalAmount3>
										<Amount3>
											<Editor>
												<ClassName>BravoNumericInputBox</ClassName>
												<Expr>!Empty(OriginalAmount3)</Expr>
											</Editor>
											<Width>90</Width>
											<Style>BackColor:LavenderBlush;TextAlign:RightTop;Format:"C";</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Tiền thuế {=CONFIG('M_Ma_Tte0')}</Vietnamese>
														<English>VAT amount {=CONFIG('M_Ma_Tte0')}</English>
														<Chinese>增值税额{=CONFIG('M_Ma_Tte0')}</Chinese>
														<Japanese>付加価値税の額{=CONFIG('M_Ma_Tte0')}</Japanese>
														<Korean>부가 가치세 금액{=CONFIG('M_Ma_Tte0')}.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</Amount3>
										<AtchDocDate>
											<Editor>
												<ClassName>BravoDateInputBox</ClassName>
											</Editor>
											<Style>BackColor:LavenderBlush;TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Ngày HĐ</Vietnamese>
														<English>Inv. Date</English>
														<Chinese>账单日</Chinese>
														<Japanese>ビル日</Japanese>
														<Korean>빌 날짜다.</Korean>
													</Text>
													<Style>UserData:AtchDocDate;</Style>
												</Row_0>
												<Row_1>
													<Style>UserData:AtchDocDate;</Style>
												</Row_1>
											</Rows>
										</AtchDocDate>
										<AtchDocNo>
											<Editor>
												<ClassName>BravoTextBox</ClassName>
												<bRestrictedUnicode>True</bRestrictedUnicode>
												<CharacterCasing>Upper</CharacterCasing>
											</Editor>
											<Style>BackColor:LavenderBlush;TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Số HĐ</Vietnamese>
														<English>Inv. No.</English>
														<Chinese>账单号码</Chinese>
														<Japanese>ビル·ナンバー</Japanese>
														<Korean>빌은 수.</Korean>
													</Text>
													<Style>UserData:AtchDocNo;</Style>
												</Row_0>
												<Row_1>
													<Style>UserData:AtchDocNo;</Style>
												</Row_1>
											</Rows>
										</AtchDocNo>
										<AtchDocFormNo>
											<Editor>
												<ClassName>BravoTextBox</ClassName>
												<bRestrictedUnicode>True</bRestrictedUnicode>
												<CharacterCasing>Upper</CharacterCasing>
											</Editor>
											<Style>BackColor:LavenderBlush;TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mẫu số</Vietnamese>
														<English>Form No.</English>
														<Chinese>表格编号</Chinese>
														<Japanese>書式番号</Japanese>
														<Korean>문서 번호</Korean>
													</Text>
													<Style>UserData:AtchDocFormNo;</Style>
												</Row_0>
												<Row_1>
													<Style>UserData:AtchDocFormNo;</Style>
												</Row_1>
											</Rows>
										</AtchDocFormNo>
										<ReceiptDate_EO>
											<Style>TextAlign:LeftTop;</Style>
											<Width>95</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Hạn nhập kho đơn hàng sớm</Vietnamese>
														<English>Early order receipt due date</English>
														<Japanese>早期注文受付締切日</Japanese>
														<Chinese>早期订单接收截止日期</Chinese>
														<Korean>조기 주문 접수 마감일</Korean>
													</Text>
												</Row_0>
											</Rows>
										</ReceiptDate_EO>
										<DiscountRate_EO>
											<Style>TextAlign:RightTop;Format:P2;</Style>
											<Width>95</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Chiết khấu đơn hàng sớm (%)</Vietnamese>
														<English>Early order discount rate</English>
														<Japanese>早期注文割引率</Japanese>
														<Chinese>提前订购折扣率</Chinese>
														<Korean>조기 주문 할인율</Korean>
													</Text>
												</Row_0>
											</Rows>
										</DiscountRate_EO>
										<BizDocId_PO>
											<Editor>
												<FilterKey>CustomerId = {=ISNULL(Parent.CustomerId, 0)} AND DocDate&lt;=CAST('{=Parent.DocDate}' AS DATE) AND PostSL=1 AND ISNULL(Closed,0)=0 AND IsActive=True</FilterKey>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>BizDocPO2</LookupKey>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>120</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đơn đặt hàng mua</Vietnamese>
														<English>Purchase order</English>
														<Japanese>購入を注文します</Japanese>
														<Chinese>订购购买</Chinese>
														<Korean>주문 구매</Korean>
													</Text>
												</Row_0>
											</Rows>
										</BizDocId_PO>
										<ClosedDate>
											<Editor>
												<ClassName>BravoDateInputBox</ClassName>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Ngày đóng</Vietnamese>
														<English>Closed date</English>
														<Chinese>关闭日期</Chinese>
														<Japanese>閉鎖日</Japanese>
														<Korean>종료일</Korean>
													</Text>
												</Row_0>
											</Rows>
										</ClosedDate>
										<SpeakerBOMTypeName>
											<Style>TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Loại BOM loa</Vietnamese>
														<English>Speaker BOM type</English>
														<Japanese>スピーカーBOMタイプ</Japanese>
														<Chinese>扬声器BOM类型</Chinese>
														<Korean>스피커 BOM 유형</Korean>
													</Text>
												</Row_0>
											</Rows>
										</SpeakerBOMTypeName>
										<SpeakerBOMCode>
											<Style>TextAlign:LeftTop;</Style>
											<Width>90</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mã BOM loa</Vietnamese>
														<English>Speaker BOM code</English>
														<Japanese>スピーカーBOMコード</Japanese>
														<Chinese>扬声器BOM代码</Chinese>
														<Korean>스피커 BOM 코드</Korean>
													</Text>
												</Row_0>
											</Rows>
										</SpeakerBOMCode>
										<BizDocId_RR>
											<Editor>
												<bindingMembers>
													<StatsDocId_SN>StatsDocId_SN</StatsDocId_SN>
													<BizDocId_DO>BizDocId_DO</BizDocId_DO>
												</bindingMembers>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>BizDocRR</LookupKey>
												<FilterKey>CustomerId={=ISNULL(Parent.CustomerId,0)} AND DocDate&lt;=CAST('{=Parent.DocDate}' AS DATE);</FilterKey>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>120</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Yêu cầu trả hàng</Vietnamese>
														<English>Sales return request</English>
														<Chinese>退货申请</Chinese>
														<Japanese>返品依頼</Japanese>
														<Korean>반품 요청</Korean>
													</Text>
													<Style>UserData:BizDocId_TH;</Style>
												</Row_0>
												<Row_1>
													<Style>UserData:BizDocId_TH;</Style>
												</Row_1>
											</Rows>
										</BizDocId_RR>
										<Remark>
											<Editor>
												<ClassName>BravoTextBox</ClassName>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>200</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Ghi chú</Vietnamese>
														<English>Note</English>
														<Chinese>备注</Chinese>
														<Japanese>発言</Japanese>
														<Korean>레마르크.</Korean>
													</Text>
												</Row_0>
											</Rows>
										</Remark>
									</Cols>
									<Text>
										<Vietnamese>Chi tiết mặt hàng</Vietnamese>
										<English>Item details</English>
										<Chinese>项目细节</Chinese>
										<Japanese>アイテムの詳細</Japanese>
										<Korean>항목 세부 모습입니다.</Korean>
										<French>grdChild_ChildTable_Detail</French>
									</Text>
								</Item_Detail>
								<Item_AtchFile>
									<DataMember>vB20FileStore</DataMember>
									<Cols>
										<FileName>
											<FileHandle>
												<AllowFileType>All</AllowFileType>
												<FileSizeLimit>8388608</FileSizeLimit>
												<DialogFileFilter>DocumentFiles,ImageFiles</DialogFileFilter>
												<FileOverwriteOption>Overwrite</FileOverwriteOption>
												<DisplayFileNameOnly>True</DisplayFileNameOnly>
												<DestinationFolder>CONFIG('M_DefaultSubFolder_Data') + '/' + NEWID()</DestinationFolder>
												<selectedMembers>
													<FileSize>FileSize</FileSize>
													<FileReadTimeUTC>LastUploaded</FileReadTimeUTC>
													<FileNameWithoutExtension>FileNameWithoutExtension</FileNameWithoutExtension>
													<FileExtension>FileExtension</FileExtension>
												</selectedMembers>
											</FileHandle>
											<Width>450</Width>
											<Style>TextAlign:LeftTop;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Tài liệu/Liên kết</Vietnamese>
														<English>Document/Path</English>
														<Japanese>ファイル/パス</Japanese>
														<Chinese>文件/路径</Chinese>
														<Korean>파일/경로</Korean>
													</Text>
												</Row_0>
											</Rows>
										</FileName>
										<Description>
											<Editor>
												<ClassName>BravoTextBox</ClassName>
											</Editor>
											<Width>360</Width>
											<Style>TextAlign:LeftTop;WordWrap:True;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mô tả</Vietnamese>
														<English>Description</English>
														<Japanese>説明</Japanese>
														<Chinese>描述</Chinese>
														<Korean>설명</Korean>
													</Text>
												</Row_0>
											</Rows>
										</Description>
										<FileSize>
											<Width>92</Width>
											<Style>TextAlign:RightTop;Format:N0;</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Dung lượng (KB)</Vietnamese>
														<English>File size (KB)</English>
														<Japanese>ファイルサイズ (KB)</Japanese>
														<Chinese>文件大小 (KB)</Chinese>
														<Korean>파일 크기 (KB)</Korean>
													</Text>
												</Row_0>
											</Rows>
										</FileSize>
										<LastUploaded>
											<Editor>
												<ClassName>BravoDateInputBox</ClassName>
												<CurrentTimeZone>False</CurrentTimeZone>
												<Expr>False</Expr>
											</Editor>
											<Width>130</Width>
											<Style>Format:"dd/MM/yyyy HH:mm:ss";</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Sửa đổi gần nhất</Vietnamese>
														<English>Last uploaded</English>
														<Japanese>最終アップロード</Japanese>
														<Chinese>上次上传</Chinese>
														<Korean>마지막 업로드</Korean>
													</Text>
												</Row_0>
											</Rows>
										</LastUploaded>
									</Cols>
									<Text>
										<Vietnamese>Tài liệu đính kèm</Vietnamese>
										<English>File attachment</English>
										<Japanese>添付ファイル</Japanese>
										<Chinese>文件附件</Chinese>
										<Korean>파일 첨부 파일</Korean>
									</Text>
								</Item_AtchFile>
							</Items>
						</BravoGridContainer1>
					</Controls>
				</Panel1>
				<Panel2>
					<Controls>
						<BravoGridContainer2>
							<ClassName>BravoGridContainer</ClassName>
							<Assembly>Bravo.DataEditor</Assembly>
							<Dock>Fill</Dock>
							<Items>
								<ItemDetail_Part>
									<DataMember>Ct10</DataMember>
									<Text>
										<Vietnamese>Chi tiết thành phần</Vietnamese>
										<English>Part detail</English>
									</Text>
									<Cols>
										<ItemId>
											<Editor>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>Item</LookupKey>
												<SelectKey>IsGroup=False</SelectKey>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>100</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mã hàng bộ</Vietnamese>
														<English>Set item</English>
														<Chinese>项目</Chinese>
														<Japanese>アイテム</Japanese>
														<Korean>항목.</Korean>
													</Text>
												</Row_0>
											</Rows>
										</ItemId>
										<PartItemId>
											<Editor>
												<bindingMembers>
													<Name>PartItemName</Name>
													<Unit>Unit</Unit>
												</bindingMembers>
												<ClassName>BravoLookupBox</ClassName>
												<LookupKey>Item</LookupKey>
												<SelectKey>IsGroup=False</SelectKey>
											</Editor>
											<Style>TextAlign:LeftTop;</Style>
											<Width>100</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Mã hàng</Vietnamese>
														<English>Item</English>
														<Chinese>项目</Chinese>
														<Japanese>アイテム</Japanese>
														<Korean>항목.</Korean>
													</Text>
												</Row_0>
											</Rows>
										</PartItemId>
										<PartItemName>
											<Style>TextAlign:LeftTop;</Style>
											<Width>252</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Tên hàng hóa</Vietnamese>
														<English>Item name</English>
														<Japanese>アイテム名</Japanese>
														<Chinese>项名称</Chinese>
														<Korean>항목 이름</Korean>
													</Text>
												</Row_0>
											</Rows>
										</PartItemName>
										<Unit>
											<Style>TextAlign:LeftTop;</Style>
											<Width>45</Width>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Đvt</Vietnamese>
														<English>Unit</English>
														<Chinese>单位</Chinese>
														<Japanese>ユニット</Japanese>
														<Korean>단위</Korean>
													</Text>
												</Row_0>
											</Rows>
										</Unit>
										<Quantity>
											<Editor>
												<ClassName>BravoQuantityInputBox</ClassName>
											</Editor>
											<Width>70</Width>
											<Style>TextAlign:RightTop;Format:"Q";</Style>
											<Rows>
												<Row_0>
													<Text>
														<Vietnamese>Số lượng</Vietnamese>
														<English>Quantity</English>
														<Chinese>数量</Chinese>
														<Japanese>数量</Japanese>
														<Korean>양이냐.</Korean>
														<French />
													</Text>
												</Row_0>
											</Rows>
										</Quantity>
									</Cols>
								</ItemDetail_Part>
							</Items>
						</BravoGridContainer2>
					</Controls>
				</Panel2>
			</splitMain>
			<panelSummary>
				<Row />
				<Anchor>Top,Bottom,Left,Right</Anchor>
				<Column>0</Column>
				<Cols>
					<Column_1>
						<SizeType>Percent</SizeType>
						<Width>45</Width>
					</Column_1>
					<Column_3>
						<SizeType>Percent</SizeType>
						<Width>45</Width>
					</Column_3>
					<Column_4>
						<SizeType>Percent</SizeType>
						<Width>9</Width>
					</Column_4>
					<Column_5>
						<SizeType>AutoSize</SizeType>
					</Column_5>
				</Cols>
				<Controls>
					<lblDescription>
						<Text>
							<Vietnamese>Diễn giải</Vietnamese>
							<English>Description</English>
							<Chinese>描述</Chinese>
							<Japanese>説明</Japanese>
							<Korean>설명.</Korean>
						</Text>
						<Row />
						<Column>0</Column>
					</lblDescription>
					<txtDescription>
						<ClassName>BravoTextBox</ClassName>
						<DataMember>Description</DataMember>
						<MultiLine>True</MultiLine>
						<Column>1</Column>
						<ColumnSpan>3</ColumnSpan>
						<RowSpan>3</RowSpan>
						<Anchor>15</Anchor>
					</txtDescription>
					<lblTotalOriginalAmount0>
						<ClassName>BravoLabel</ClassName>
						<Text>
							<Vietnamese>Thành tiền</Vietnamese>
							<English>Amount</English>
							<Chinese>总金额</Chinese>
							<Japanese>合計金額</Japanese>
							<Korean>총 금액입니다.</Korean>
						</Text>
						<Row>0</Row>
						<Column>5</Column>
					</lblTotalOriginalAmount0>
					<txtTotalOriginalAmount0>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<DataMember>TotalOriginalAmount0</DataMember>
						<Width>100</Width>
						<TextAlign>Right</TextAlign>
						<Column>6</Column>
						<DisabledForeColor>Black</DisabledForeColor>
						<Style>Format:N2;</Style>
						<fontStyle>Bold</fontStyle>
					</txtTotalOriginalAmount0>
					<txtTotalAmount0>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<DataMember>TotalAmount0</DataMember>
						<Width>100</Width>
						<Column>7</Column>
						<TextAlign>Right</TextAlign>
						<DisabledForeColor>Black</DisabledForeColor>
						<Style>Format:C;</Style>
						<fontStyle>Bold</fontStyle>
					</txtTotalAmount0>
					<lblTong_OriginalAmount3>
						<ClassName>BravoLabel</ClassName>
						<Text>
							<Vietnamese>Tiền VAT.</Vietnamese>
							<English>VAT amount</English>
							<Chinese>增值税金额</Chinese>
							<Japanese>付加価値税の額</Japanese>
							<Korean>부가 가치세 금액입니다.</Korean>
						</Text>
						<Row />
						<Column>5</Column>
					</lblTong_OriginalAmount3>
					<txtTong_OriginalAmount3>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<BackColor>LavenderBlush</BackColor>
						<DataMember>TotalOriginalAmount3</DataMember>
						<Width>100</Width>
						<TextAlign>Right</TextAlign>
						<Column>6</Column>
						<DisabledForeColor>Black</DisabledForeColor>
						<Style>Format:N2;</Style>
						<fontStyle>Bold</fontStyle>
					</txtTong_OriginalAmount3>
					<txtTong_Amount3>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<Format>C</Format>
						<DataMember>TotalAmount3</DataMember>
						<TextAlign>Right</TextAlign>
						<Width>100</Width>
						<Column>7</Column>
						<DisabledForeColor>Black</DisabledForeColor>
						<fontStyle>Bold</fontStyle>
					</txtTong_Amount3>
					<lblTotalOriginalAmount>
						<ClassName>BravoLabel</ClassName>
						<Text>
							<Vietnamese>Tổng cộng</Vietnamese>
							<English>Grand total</English>
							<Chinese>累计</Chinese>
							<Japanese>総計</Japanese>
							<Korean>그랜드.</Korean>
						</Text>
						<Row />
						<Column>5</Column>
					</lblTotalOriginalAmount>
					<txtTotalOriginalAmount>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<DataMember>TotalOriginalAmount</DataMember>
						<Width>100</Width>
						<TextAlign>Right</TextAlign>
						<Column>6</Column>
						<DisabledForeColor>Black</DisabledForeColor>
						<Style>Format:N2;</Style>
						<fontStyle>Bold</fontStyle>
					</txtTotalOriginalAmount>
					<txtTotalAmount>
						<ClassName>BravoNumericInputBox</ClassName>
						<TabStop>False</TabStop>
						<ReadOnly>True</ReadOnly>
						<Format>C</Format>
						<TextAlign>Right</TextAlign>
						<DataMember>TotalAmount</DataMember>
						<Width>100</Width>
						<Column>7</Column>
						<DisabledForeColor>Black</DisabledForeColor>
						<fontStyle>Bold</fontStyle>
					</txtTotalAmount>
				</Controls>
				<AutoSize>True</AutoSize>
			</panelSummary>
		</Controls>
	</panelEditor>
	<panelCommand>
		<Items>
			<SaveAndNew />
			<SaveAndClose />
			<SaveLocal />
			<CloseWindow />
			<chkIsDraftData>
				<ClassName>BravoCheckBox</ClassName>
				<DataMember>IsDraftData</DataMember>
				<Style>ForeColor:Red;Font:,,style=Bold;</Style>
				<Text>
					<Vietnamese>Lưu nháp</Vietnamese>
					<English>Save as draft</English>
					<Chinese>保存为草稿</Chinese>
					<Japanese>下書き保存</Japanese>
					<Korean>초안으로 저장</Korean>
				</Text>
			</chkIsDraftData>
			<chkDocumentViewStyle>
				<ClassName>BravoCheckBox</ClassName>
				<DataMember>DocumentViewStyle</DataMember>
				<Visible>True</Visible>
				<Text>
					<Vietnamese>Xem rút gọn</Vietnamese>
					<English>Compact view</English>
					<Chinese>紧凑视图</Chinese>
					<Japanese>コンパクトビュー</Japanese>
					<Korean>컴팩트 보기</Korean>
				</Text>
			</chkDocumentViewStyle>
		</Items>
	</panelCommand>
	<showCommandButtons>Custom</showCommandButtons>
</root>