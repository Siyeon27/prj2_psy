<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>구매자 가이드 - Crepic</title>

    <link href="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@300;400;500;700&display=swap" rel="stylesheet">

    <style>
        /* --- 1. Global Styles --- */
        :root {
            --primary-color: #3b82f6;
            --primary-dark: #2563eb;
            --primary-light: #eff6ff;
            --text-dark: #1f2937;
            --text-gray: #6b7280;
            --border-radius: 12px;
            --box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.05), 0 4px 6px -2px rgba(0, 0, 0, 0.02);
        }

        body { 
            font-family: 'Noto Sans KR', sans-serif; 
            color: var(--text-dark); 
            background-color: #fcfcfc; 
            line-height: 1.7; 
            position: relative; 
        }
        
        a, a:hover, a:focus { text-decoration: none; transition: 0.2s; }
        .page-wrap { padding-bottom: 80px; min-height: 800px; }

        /* --- 2. Top Hero Section --- */
        .guide-top-title-wrap { 
            background: linear-gradient(135deg, #f8f9fa 0%, #eef2f6 100%);
            padding: 60px 0; 
            text-align: center; 
            margin-bottom: 50px; 
            border-bottom: 1px solid #e5e7eb;
        }
        .guide-top-title-wrap p { 
            color: var(--primary-color); font-weight: 700; margin-bottom: 12px; font-size: 16px; letter-spacing: 1px; text-transform: uppercase;
        }
        .guide-top-title-wrap h3 { 
            font-weight: 800; color: #111; margin-top: 0; font-size: 32px; word-break: keep-all;
        }

        /* --- 3. Sidebar Navigation (Sticky Fix) --- */
        /* 중요: 사이드바가 끝까지 따라오게 하려면 부모 row가 flex여야 함 */
        .flex-row {
            display: flex;
            flex-wrap: wrap;
        }

        #sidebar-menu { 
            position: relative; 
            padding-right: 30px; 
        }

        /* ★ 핵심: position: sticky 적용 ★ */
        .docs-sidebar {
            position: -webkit-sticky; /* 사파리 브라우저용 */
            position: sticky;
            top: 20px; /* 화면 상단에서 20px 떨어진 곳에 고정 */
            width: 100%;
            z-index: 100;
        }

        /* 메뉴 디자인 */
        .docs-sidebar .nav > li > a { 
            display: block; 
            padding: 12px 20px; 
            font-size: 15px; 
            color: var(--text-gray); 
            border-left: 3px solid transparent;
            margin-bottom: 2px;
            font-weight: 500;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            border-radius: 0 8px 8px 0;
        }
        
        .docs-sidebar .nav > li > a:hover { 
            color: var(--primary-color); 
            background-color: #f9fafb;
            padding-left: 25px;
        }

        /* Active 상태 */
        .docs-sidebar .nav > li.active > a,
        .docs-sidebar .nav > li.active > a:hover,
        .docs-sidebar .nav > li.active > a:focus { 
            color: var(--primary-dark); 
            background-color: var(--primary-light); 
            border-left-color: var(--primary-color);
            font-weight: 700; 
            padding-left: 25px;
            box-shadow: 0 2px 5px rgba(59, 130, 246, 0.05);
        }

        /* 서브 메뉴 */
        .docs-sidebar .nav .sub-menu { display: none; padding-left: 0; list-style: none; margin-top: 0;}
        .docs-sidebar .nav > li.active .sub-menu { display: block; padding-bottom: 10px; background-color: var(--primary-light); border-radius: 0 0 8px 0;}
        
        .docs-sidebar .nav .sub-menu li a { 
            font-size: 13px; 
            padding: 8px 15px 8px 35px;
            color: #777; 
            text-decoration: none; 
            display: block;
            transition: 0.2s;
            border-left: 3px solid transparent; 
        }
        .docs-sidebar .nav .sub-menu li a:hover { color: var(--primary-color); }
        .docs-sidebar .nav .sub-menu li.active a { color: var(--primary-dark); font-weight: 600; }

        /* --- 4. Content Styles --- */
        .guide-section { padding-left: 10px; }
        .guide-section h1.page-header { border-bottom: 2px solid #f3f4f6; margin-bottom: 40px; padding-bottom: 15px; font-size: 36px; font-weight: 800; color: #111; margin-top: 0; letter-spacing: -1px; }
        
        /* 앵커 위치 보정 (Sticky 헤더 등 고려) */
        .guide-section h1, .guide-section h3 { padding-top: 40px; margin-top: -20px; }
        
        .guide-section h3 { font-size: 24px; font-weight: 700; margin-bottom: 25px; color: #111; display: flex; align-items: center; }
        .guide-section h3::before { content: ''; display: inline-block; width: 6px; height: 24px; background-color: var(--primary-color); margin-right: 12px; border-radius: 3px; }
        .guide-section h4.collection-title { font-size: 18px; font-weight: 700; margin-bottom: 15px; margin-top: 30px; color: #444; }
        
        .h3-p { font-size: 16px; color: #555; margin-bottom: 12px; }
        .guide-important-text { background-color: #fff; padding: 20px 25px; border: 1px solid #e5e7eb; border-left: 5px solid var(--primary-color); border-radius: 8px; color: #4b5563; font-size: 15px; margin: 25px 0; box-shadow: var(--box-shadow); }
        
        .first-ul, .second-ul { padding-left: 20px; margin-bottom: 20px; }
        .first-ul > li { margin-bottom: 10px; color: #4b5563; position: relative; list-style: none; padding-left: 5px;}
        .first-ul > li::before { content: '•'; color: var(--primary-color); font-weight: bold; display: inline-block; width: 1em; margin-left: -1em; }

        .bold { font-weight: 700; color: #222; }
        .color-point { color: var(--primary-color); }
        .color-red { color: #ef4444; }
        .align-c { text-align: center; }
        .guide_link { color: var(--primary-color); font-weight: 500; padding: 2px 4px; border-radius: 4px; transition: 0.2s; }
        .guide_link:hover { background-color: var(--primary-light); text-decoration: none; color: #2563eb; }

        .panel-body { padding: 0; border: none; box-shadow: none;}
        table.collection-content { width: 100%; border-collapse: separate; border-spacing: 0; margin-bottom: 30px; font-size: 14px; border-radius: var(--border-radius); overflow: hidden; box-shadow: var(--box-shadow); border: 1px solid #e5e7eb; }
        table.collection-content th, table.collection-content td { padding: 15px 18px; vertical-align: middle; border-bottom: 1px solid #eee; border-right: 1px solid #eee; }
        table.collection-content th { background-color: #f8fafc; font-weight: 700; text-align: center; color: #333; border-bottom: 2px solid #e5e7eb; }
        table.collection-content tr:last-child td { border-bottom: none; }
        table.collection-content tr td:last-child { border-right: none; }
        table.collection-content th:last-child { border-right: none; }
        table.collection-content tbody tr:hover { background-color: #fbfbfb; }

        @media (max-width: 991px) {
            #sidebar-menu { display: none; }
            .guide-section { padding-left: 0; }
            .guide-top-title-wrap h3 { font-size: 24px; padding: 0 15px;}
        }
    </style>
</head>
<body data-spy="scroll" data-target=".docs-sidebar" data-offset="100">

    <jsp:include page="header.jsp" flush="false" />

    <div class="page-wrap">
        <div class="guide-top-title-wrap">
            <div class="container">
                <p><i class="fa-solid fa-book-open"></i> BUYER GUIDE</p>
                <h3>Crepic에서 이미지를 구매하시기 전에<br class="visible-xs"> 꼼꼼히 살펴보시기 바랍니다!</h3>
            </div>
        </div>

        <div class="container">
            <div class="row flex-row">
                <div id="sidebar-menu" class="col-md-3 hidden-sm hidden-xs">
                    <nav class="docs-sidebar nav">
                        <ul class="main-menu nav">
                            </ul>
                    </nav>
                </div>

                <div id="static-content" class="col-md-9">
                    <div class="guide-section">
                        <h1 id="par-1" class="page-header">구매자 가이드</h1>
                        
                        <h3 id="sub-par-1-1">1. 구매자 이미지 사용 신청(회원 가입)</h3>
                        <p class="h3-p">간단한 이미지 사용 신청(회원 가입) 후, 원하는 이미지를 검색해보세요.</p>
                        <p class="h3-p" style="margin-top: 10px;">
                            <a class="guide_link" href="<%=ctx%>/register/step1_agreement.jsp">
                                <i class="fa-solid fa-circle-check"></i> [이미지 사용 신청 절차 확인하기]
                            </a>
                        </p>
                        <br/>
                        
                        <div class="downloader-register" style="display: none;">
                            <img class="pb10" src="https://cdn.crowdpic.net/images/guide/downloader_guide_01.jpg" width="100%" style="margin-bottom:10px; border-radius: 8px;">
                            <img class="pb10" src="https://cdn.crowdpic.net/images/guide/downloader_guide_02.jpg" width="100%" style="margin-bottom:10px; border-radius: 8px;">
                        </div>

                        <div class="guide-important-text">
                            <strong><i class="fa-solid fa-circle-info"></i> 중요:</strong> 하나의 계정으로 1인(개인) 사용 또는 1회사(단체) 사용을 원칙으로 합니다.
                        </div>
                        <p class="h3-p">개인의 경우, 생성된 계정을 개인 본인만 사용할 수 있습니다. 단, 기업 및 특정 단체에서 계정을 생성해 주시는 경우, 기업명 및 단체명으로 가입해주신 뒤 하나의 계정을 공유하여 사용해주시면 됩니다.</p>

                        <h3 id="sub-par-1-2">2. 이미지의 저작권 및 이용권</h3>
                        <ul class="first-ul">
                            <li>원칙적으로, 이미지의 저작권은 창작자인 작가 회원에게 있습니다. 따라서, 이미지를 구매한다는 것은 그 이미지의 저작권까지 구매하는 것이 아닌, 이용권만을 구매하는 것입니다.</li>
                            <li class="bold">Crepic에서 구매한 이미지는 ‘<a class="guide_link" href="#sub-par-1-6">이미지 사용 제한</a>’ 사항 외에 어떤 용도로든 사용할 수 있습니다.</li>
                            <li>한번 구매하여 다운로드한 이미지는 기간 제한 없이 평생 사용할 수 있습니다.</li>
                            <li>구매한 모든 이미지는 7일 내의 재 다운로드 기간이 주어지며, <span class="bold color-point">로그인 → 사이트 우측 상단 프로필 클릭 → [구매한 이미지]</span> 에서 해당 이미지를 무제한 재 다운로드 하실 수 있습니다. 단, 재 다운로드 기간 만료 후에는 다시 해당 이미지를 구매하셔야 합니다.</li>
                            <li class="bold">구매 후 다운로드한 이미지는 자유롭게 보정 및 편집하여 사용할 수 있습니다.</li>
                        </ul>
                        <div class="guide-important-text">
                            <strong><i class="fa-solid fa-triangle-exclamation"></i> 불펌 금지:</strong> 정상적인 방법으로 구매 후 다운로드하지 않고, 워터마크가 있는 섬네일 이미지 및 서비스 내 노출되는 모든 이미지를 무단으로 캡처 및 스크랩하여 사용하는 불펌행위를 금합니다.
                        </div>

                        <h3 id="sub-par-1-3">3. 사용범위</h3>
                        <p class="h3-p guide-sub-title bold" style="font-size: 18px; margin-top: 10px;">[상업적 사용 가능] 이미지란?</p>
                        <p class="h3-p">'상업적 사용 가능' 이미지는 재산권 및 초상권이 해결된 안전한 이미지로, 광고 및 마케팅, 프로모션 콘텐츠 등 상업적 목적으로 사용될 수 있습니다.</p>
                        <div class="guide-important-text" style="background-color: #f8fafc; border-left-color: #64748b;">
                            <span class="bold" style="display:block; margin-bottom:10px; color:#333;">💡 [상업적 용도의 예시]</span>
                            <ul class="first-ul" style="margin-bottom:0;">
                                <li>웹 디자인 (홈페이지, 웹 배너, 팝업, 뉴스레터, 쇼핑몰, 블로그, SNS 등)</li>
                                <li>모바일 디자인 (모바일 홈페이지, 애플리케이션 등)</li>
                                <li>영상 디자인</li>
                                <li>인쇄 디자인 (제품 패키지, 명함, 엽서, 실사 출력, 브로셔, 사보, 카탈로그, 출판물 등)</li>
                                <li>광고 디자인 (옥외광고, 신문광고, 홍보용 포스터, 현수막, 전단 등)</li>
                                <li>출판물 (서적, e-book, 교과서, 학습지, 단행본 등)</li>
                                <li>기타 상업적 용도의 모든 콘텐츠</li>
                            </ul>
                        </div>
                        <p class="h3-p guide-sub-title bold" style="font-size: 18px; margin-top: 30px;">[비 상업적 사용 가능] 이미지란?</p>
                        <p class="h3-p">‘비 상업적 사용 가능’ 이미지는 재산권 및 초상권이 해결되지 않은 이미지로, 광고 및 마케팅, 프로모션 콘텐츠 등 상업적 목적으로는 사용이 불가합니다.</p>
                        <div class="guide-important-text" style="background-color: #fff1f2; border-left-color: #fb7185;">
                            <span class="bold" style="display:block; margin-bottom:10px; color:#be123c;">🚫 [비 상업적 용도의 예시]</span>
                            <ul class="first-ul" style="margin-bottom:0;">
                                <li>뉴스 기사를 포함한 보도 전용</li>
                                <li>기타 뉴스 가치가 있는 용도</li>
                                <li>기타 비 상업적인 용도</li>
                            </ul>
                        </div>
                        <p class="h3-p">비 상업적 사용 가능 이미지를 이용 시, 추후 복잡한 저작권 문제를 방지하기 위해 반드시 출처를 표기해야 합니다.</p>
                        <ul class="first-ul">
                            <li>출처 표기 방법 : crepic / Crepic</li>
                        </ul>

                        <h3 id="sub-par-1-5">4. 라이선스</h3>
                        <div class="panel-body">
                            <h4 class="collection-title"><i class="fa-solid fa-table"></i> 라이선스 안내표</h4>
                            <table class="collection-content align-c">
                                <thead>
                                <tr>
                                    <th class="align-c" style="width: 80px;">구분</th>
                                    <th class="align-c" style="width: 350px;" colspan="2">용도</th>
                                    <th class="align-c" colspan="3">라이선스</th>
                                </tr>
                                </thead>
                                <tbody>
                                <tr>
                                    <td class="align-c" rowspan="4" style="font-weight:bold; color: #555;">디지털용</td>
                                    <td class="cell-title" rowspan="3">상업적 목적</td>
                                    <td class="cell-title">웹 디자인 (홈페이지, 웹 배너, 팝업, 뉴스레터, 쇼핑몰, 블로그, SNS , e-book 등)</td>
                                    <td class="cell-2Jk4 align-c" colspan="3" rowspan="4"><span class="label label-primary" style="padding:5px 10px; font-size:12px;">일반 라이선스</span></td>
                                </tr>
                                <tr>
                                    <td class="cell-title">모바일 디자인 (모바일 홈페이지, 애플리케이션 등)</td>
                                </tr>
                                <tr>
                                    <td class="cell-title">영상 디자인</td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="2">비 상업적 / 개인적 목적으로 사용</td>
                                </tr>
                                <tr>
                                    <td class="align-c" rowspan="4" style="font-weight:bold; color: #555;">인쇄용</td>
                                    <td class="cell-title" rowspan="3">상업적 목적</td>
                                    <td class="cell-title" colspan="2">인쇄 디자인 (제품 패키지, 명함, 엽서, 실사 출력, 브로셔, 사보, 카탈로그, 출판물 등)</td>
                                    <td class="cell-2Jk4 align-c" rowspan="4">
                                        <span class="bold">1 ~ 1,000부 까지</span><br>
                                        <span class="color-point bold">일반 라이선스</span>
                                    </td>
                                    <td class="cell-2Jk4 align-c" rowspan="4">
                                        <span class="bold">1,001부 부터</span><br>
                                        <span class="color-red bold">확장 라이선스</span>
                                    </td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="2">광고 디자인 <br/>(옥외광고, 신문광고, 홍보용 포스터, 현수막, 전단 등)</td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="2">출판물 (서적, 교과서, 학습지, 단행본 등)</td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="2">비 상업적 / 개인적 목적으로 사용</td>
                                </tr>
                                <tr>
                                    <td class="align-c" rowspan="3" style="font-weight:bold; color: #555;">기타</td>
                                    <td class="cell-title" colspan="3">서비스 / 플랫폼에서 유저에게 기본 이미지 제공 목적으로 활용 <br/>(1차 사용자 외, 2차 사용자에게 이용 허락)</td>
                                    <td class="cell-2Jk4" colspan="3" rowspan="3" style="background-color:#fafafa; color:#888;">
                                        사이트 하단<br>[서비스 이용 문의]
                                    </td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="3">기타 이미지 사용</td>
                                </tr>
                                <tr>
                                    <td class="cell-title" colspan="3">API 제공</td>
                                </tr>
                                </tbody>
                            </table>
                        </div>
                        <p style="color: #ff7171; font-weight: bold; margin-bottom: 20px; padding-left: 5px; font-size: 13px;">( *1000부 = 1000매 / 1000개 / 1000장 )</p>
                        
                        <div class="guide-important-text">
                            <strong><i class="fa-solid fa-cart-plus"></i> 확장 라이선스 구매 시 주의사항</strong>
                            <ul class="first-ul" style="margin-top: 10px; margin-bottom: 0;">
                                <li>제품 패키지, 엽서, 액자 등과 같은 2차 (인쇄) 저작물을 만들어 판매 및 배포할 때 제작 수량이 1,000부가 초과하는 경우, 확장 라이선스 이미지를 구매해야 합니다.</li>
                                <li>확장 라이선스로 이미지를 구매하여 특정 서비스 및 플랫폼에서, 해당 서비스 및 플랫폼을 이용 하는 2차 사용자에게 이미지 제공 목적으로 사용할 수 있습니다.<br/>
                                    단, 2차 사용자는 해당 서비스 및 플랫폼에서 제공하는 형태와 용도로만 제한적으로 이미지 사용이 가능합니다.<br/>
                                    * 케이스마다 차이가 있을 수 있으므로 반드시 문의주셔서 상담받으시기 바랍니다.<br>
                                <li>기타 이미지 사용 및 확장 라이선스 구매와 관련하여 궁금한 점이 있으시면 반드시 구매전에 문의하시기 바랍니다.</li>
                                <li>API 제공이 필요한 경우 사이트 하단 [서비스 이용 문의] 쪽으로 연락주시기 바랍니다.</li>
                            </ul>
                        </div>

                        <h3 id="sub-par-1-6">5. 이미지 사용 제한</h3>
                        <ul class="first-ul">
                            <li>Crepic의 모든 이미지는 <span class="color-red bold">재배포 / 재분배 / 재판매</span>를 할 수 없습니다.</li>
                            <li>인공지능(AI) 학습, 분석, 가공 등에 사용할 수 없습니다.</li>
                            <li>음란물 및 성인 광고, 유흥업소, 고리대금업, 기타 매춘업, 비뇨기과, 성형외과 등 사회 미풍양속과 일반 정서에 반하는 용도로 이미지를 사용할 수 없습니다.</li>
                            <li>특정 제품을 모델이 보증하는 형식의 과대광고에 인물 이미지를 사용할 수 없습니다.</li>
                            <div class="guide-important-text" style="background: #f1f5f9; border-left: 3px solid #94a3b8; font-size: 14px; padding: 15px;">
                                <strong>해당 예시</strong><br>
                                <ul class="second-ul" style="list-style-type: none; padding: 0; padding-top: 5px; font-size: 14px; margin-bottom:0;">
                                    <li>① 성형외과 비교 사진 (before & after)에 사용한 경우</li>
                                    <li>② 모델에 대한 허위사실을 기재하여 사용한 경우 (가명, 허위 신상 등)</li>
                                    <li>③ 그 외, 기타 과대광고 및 허위 광고 등에 사용된 경우</li>
                                </ul>
                            </div>
                            <li>모델의 인격권을 훼손하는 용도로 인물 이미지를 사용할 수 없습니다.</li>
                            <li>전시회 / 공모전, 로고, 심벌, 트레이드마크, 서비스마크, 상표 등에 이미지를 사용할 수 없습니다.</li>
                            <li>다운로드한 콘텐츠 및 2차 저작물에 대하여 지적 재산권의 권리등록을 금합니다.</li>
                        </ul>

                        <h3 id="sub-par-1-7">6. 폰트 사용 시 주의사항</h3>
                        <ul class="first-ul">
                            <li>이미지에 사용된 폰트는 디자인 샘플일 뿐, 함께 제공되는 것이 아닙니다. 정품 폰트를 구입하시거나 다른 폰트로 변경하여 사용하시길 바랍니다.</li>
                            <li>폰트를 교체하지 않아 발생하는 모든 법적 문제에 대해서 당사는 책임을 지지 않습니다.</li>
                        </ul>

                        <h3 id="sub-par-1-8">7. Crepic 이용 시 주의사항</h3>
                        <ul class="first-ul">
                            <li>회원의 권한을 타인에게 양도, 증여할 수 없습니다.</li>
                            <li>구매자는 Crepic 서비스 사용에 있어서 ‘<a class="guide_link" href="<%=ctx%>/view/clause/agreement_of_utilization.jsp">Crepic 이용약관</a>’ 및 ‘구매자 가이드’를 준수해야 합니다.</li>
                            <li>콘텐츠 사용 시 이용 제한에 위반될 수 있다고 우려되거나 판단이 어려운 경우에는, 회사 혹은 이미지의 저작권자(작가 회원)에게 미리 문의 후 사용해야 합니다.</li>
                        </ul>

                        <h3 id="sub-par-1-9">8. 환불</h3>
                        <ul class="first-ul">
                            <li>디지털 콘텐츠의 특성상, <span class="bold color-red">구매 완료된 이미지에 대해서는 환불이 불가능합니다.</span></li>
                            <li>사용하지 않은 충전금액에 대해서는 부분 환불이 가능합니다.</li>
                            <li>남은 충전금액의 부분 환불에 있어 프로모션 및 추가지급 금액은 계산하지 않습니다.</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <jsp:include page="footer.jsp" flush="false" />


    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
    <script src="https://maxcdn.bootstrapcdn.com/bootstrap/3.3.7/js/bootstrap.min.js"></script>
    <script type="text/javascript">
        $(document).ready(function() {
            var sidebarMainMenu = $('#sidebar-menu .main-menu');
            var staticContent = $('#static-content');

            // 1. h1 태그를 찾아 메인 메뉴 생성
            staticContent.find('h1').each(function() {
                var id = $(this).attr('id');
                var text = $(this).text();
                if(id) {
                    sidebarMainMenu.append('<li id="'+ id + '-menu"><a href="#' + id + '">' + text + '</a></li>');
                }
            });

            // 2. h3 태그를 찾아 서브 메뉴 생성
            staticContent.find('h3').each(function() {
                var id = $(this).attr('id');
                var text = $(this).text();
                var prevH1Id = $(this).prevAll('h1').first().attr('id');
                
                if (prevH1Id) {
                    var parentLi = sidebarMainMenu.find('#' + prevH1Id + '-menu');
                    if (parentLi.find('.sub-menu').length === 0) {
                        parentLi.append('<ul class="sub-menu nav"></ul>');
                    }
                    parentLi.find('.sub-menu').append('<li id="'+ id + '-menu"><a href="#' + id + '">' + text + '</a></li>');
                }
            });
            
            // ★ 스크롤 스파이 새로고침
            $('body').data('bs.scrollspy').refresh();

            // 3. 토글 버튼
            $('.downloader-register-btn').on('click', function() {
                $('.downloader-register').slideToggle();
            });

            // 4. 부드러운 스크롤 이동
            $('.docs-sidebar a').on('click', function(event) {
                if (this.hash !== "") {
                    event.preventDefault();
                    var hash = this.hash;
                    $('html, body').animate({
                        scrollTop: $(hash).offset().top - 40 
                    }, 400, function(){
                         if(history.pushState) {
                            history.pushState(null, null, hash);
                        } else {
                            window.location.hash = hash;
                        }
                    });
                }
            });
            
            // 기존의 affix JS 코드는 제거했습니다. 
            // CSS의 position: sticky가 그 역할을 완벽하게 대체합니다.
        });
    </script>
</body>
</html>